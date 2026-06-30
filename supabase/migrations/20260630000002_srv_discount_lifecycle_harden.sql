-- ============================================================================
-- SRV Discount Lifecycle Completion
-- Ensures refund/refund/release robustness and idempotency
-- ============================================================================

-- ============================================================================
-- TRIGGER: Refund pending/accepted discount request when appointment is cancelled
-- ============================================================================

create or replace function public.handle_srv_discount_on_cancellation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'cancelled' and old.status != 'cancelled' then
    -- Refund any accepted discount request
    perform public.refund_srv_discount_transfer(new.job_id);

    -- Cancel any pending discount requests
    update public.srv_discount_requests
    set status = 'cancelled'
    where job_id = new.job_id and status = 'pending';

    -- For pending requests, release hold and return to customer
    update public.srv_points_transactions t
    set status = 'cancelled'
    from public.srv_discount_requests dr
    where t.id = dr.hold_transaction_id
      and dr.job_id = new.job_id
      and dr.status = 'cancelled'
      and t.status = 'pending';

    -- Return pending points to customer
    update public.srv_points_wallets w
    set pending_points = greatest(0, pending_points - 40),
        available_points = available_points + 40
    from public.srv_discount_requests dr
    where w.profile_id = dr.customer_id
      and w.role = 'customer'
      and dr.job_id = new.job_id
      and dr.status = 'cancelled';

    -- Cancel loyalty usages too
    perform public.cancel_srv_loyalty_usage(fo.id)
    from public.offers fo
    where fo.job_id = new.job_id;
  end if;
  return new;
end;
$$;

-- Create trigger on appointments for cancellation handling
create trigger on_appointment_cancelled_srv
  after update of status on public.appointments
  for each row
  when (new.status = 'cancelled' and old.status != 'cancelled')
  execute function public.handle_srv_discount_on_cancellation();

-- ============================================================================
-- TRIGGER: Refund pending/accepted discount request when offer is cancelled
-- ============================================================================

create or replace function public.handle_srv_discount_on_offer_cancellation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'cancelled' and old.status != 'cancelled' then
    -- Cancel any pending discount requests on this offer
    update public.srv_discount_requests
    set status = 'cancelled'
    where offer_id = new.id and status = 'pending';

    -- Release hold and return to customer
    update public.srv_points_transactions t
    set status = 'cancelled'
    from public.srv_discount_requests dr
    where t.id = dr.hold_transaction_id
      and dr.offer_id = new.id
      and dr.status = 'cancelled'
      and t.status = 'pending';

    -- Return pending points to customer
    update public.srv_points_wallets w
    set pending_points = greatest(0, pending_points - 40),
        available_points = available_points + 40
    from public.srv_discount_requests dr
    where w.profile_id = dr.customer_id
      and w.role = 'customer'
      and dr.offer_id = new.id
      and dr.status = 'cancelled';

    -- Cancel loyalty usages on this offer
    perform public.cancel_srv_loyalty_usage(new.id);
  end if;
  return new;
end;
$$;

create trigger on_offer_cancelled_srv
  after update of status on public.offers
  for each row
  when (new.status = 'cancelled' and old.status != 'cancelled')
  execute function public.handle_srv_discount_on_offer_cancellation();

-- ============================================================================
-- HARDEN: Make release_srv_discount_transfer more robust
-- We recreate it with better error handling but keeping same signature
-- ============================================================================

create or replace function public.release_srv_discount_transfer(
  p_job_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request record;
  v_tx_status text;
begin
  -- Find accepted discount request for this job
  select dr.* into v_request
  from public.srv_discount_requests dr
  where dr.job_id = p_job_id and dr.status = 'accepted';

  if not found then
    return;
  end if;

  -- Check if hold transaction is still pending (idempotency guard)
  select t.status into v_tx_status
  from public.srv_points_transactions t
  where t.id = v_request.hold_transaction_id;

  if v_tx_status = 'approved' or v_tx_status = 'refunded' then
    return;
  end if;

  -- Update hold transaction to approved
  update public.srv_points_transactions
  set status = 'approved', transaction_type = 'discount_transfer_release',
      to_provider_id = v_request.provider_id, confirmed_at = now()
  where id = v_request.hold_transaction_id
    and status = 'pending';

  if not found then
    return;
  end if;

  -- Move points from customer pending to provider available
  update public.srv_points_wallets
  set pending_points = greatest(0, pending_points - v_request.points_amount)
  where profile_id = v_request.customer_id and role = 'customer';

  update public.srv_points_wallets
  set total_points = total_points + v_request.points_amount,
      available_points = available_points + v_request.points_amount
  where provider_id = v_request.provider_id and role = 'provider';

  -- Mark discount request as released
  update public.srv_discount_requests
  set status = 'released', released_at = now()
  where id = v_request.id;
end;
$$;

-- ============================================================================
-- HARDEN: Make refund_srv_discount_transfer idempotent
-- ============================================================================

create or replace function public.refund_srv_discount_transfer(
  p_job_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request record;
  v_tx_status text;
begin
  select dr.* into v_request
  from public.srv_discount_requests dr
  where dr.job_id = p_job_id and dr.status in ('accepted', 'released');

  if not found then
    return;
  end if;

  -- Check if already refunded
  select t.status into v_tx_status
  from public.srv_points_transactions t
  where t.id = v_request.hold_transaction_id;

  if v_tx_status = 'refunded' or v_tx_status = 'cancelled' then
    return;
  end if;

  -- Update transaction to refunded (only if not already)
  update public.srv_points_transactions
  set status = 'refunded'
  where id = v_request.hold_transaction_id
    and status != 'refunded'
    and status != 'cancelled';

  -- If was released, take back from provider
  if v_request.status = 'released' then
    update public.srv_points_wallets
    set available_points = greatest(0, available_points - v_request.points_amount),
        spent_points = spent_points + least(v_request.points_amount, available_points)
    where provider_id = v_request.provider_id and role = 'provider';
  end if;

  -- Return points to customer
  update public.srv_points_wallets
  set available_points = available_points + v_request.points_amount,
      pending_points = greatest(0, pending_points - v_request.points_amount)
  where profile_id = v_request.customer_id and role = 'customer';

  -- Mark as refunded
  update public.srv_discount_requests
  set status = 'refunded'
  where id = v_request.id;
end;
$$;
