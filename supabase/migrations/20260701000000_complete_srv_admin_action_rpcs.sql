-- ============================================================================
-- Complete SRV admin action RPC coverage
-- ============================================================================

create or replace function public.is_srv_admin_request()
returns boolean
language sql
security definer
set search_path = ''
as $$
  select auth.role() = 'service_role'
    or exists (
      select 1
      from public.profiles
      where id = auth.uid()
        and role = 'admin'
    );
$$;

create or replace function public.admin_approve_srv_transaction(
  p_transaction_id uuid,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tx record;
  v_wallet_id uuid;
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  select * into v_tx
  from public.srv_points_transactions
  where id = p_transaction_id;

  if not found then
    raise exception 'Transaction not found'
      using errcode = 'PT404';
  end if;

  if v_tx.status != 'under_review' then
    raise exception 'Transaction is not under review'
      using errcode = 'PT409';
  end if;

  update public.srv_points_transactions
  set status = 'approved',
      risk_flag = false,
      admin_note = p_admin_note,
      confirmed_at = now()
  where id = p_transaction_id;

  if v_tx.transaction_type in ('service_reward', 'provider_satisfaction_bonus') then
    if v_tx.to_profile_id is not null then
      select id into v_wallet_id
      from public.srv_points_wallets
      where profile_id = v_tx.to_profile_id
        and role = 'customer';

      if v_wallet_id is not null then
        update public.srv_points_wallets
        set total_points = total_points + v_tx.points_amount,
            available_points = available_points + v_tx.points_amount
        where id = v_wallet_id;
      end if;
    end if;
  elsif v_tx.transaction_type = 'discount_transfer_hold' then
    if v_tx.to_provider_id is not null then
      select id into v_wallet_id
      from public.srv_points_wallets
      where provider_id = v_tx.to_provider_id
        and role = 'provider';

      if v_wallet_id is not null then
        update public.srv_points_wallets
        set total_points = total_points + v_tx.points_amount,
            available_points = available_points + v_tx.points_amount
        where id = v_wallet_id;
      end if;
    end if;
  end if;

  return jsonb_build_object('success', true, 'approved', true);
end;
$$;

create or replace function public.admin_cancel_srv_transaction(
  p_transaction_id uuid,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tx record;
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  select * into v_tx
  from public.srv_points_transactions
  where id = p_transaction_id;

  if not found then
    raise exception 'Transaction not found'
      using errcode = 'PT404';
  end if;

  update public.srv_points_transactions
  set status = 'cancelled',
      admin_note = p_admin_note
  where id = p_transaction_id;

  if v_tx.transaction_type = 'discount_transfer_hold'
      and v_tx.from_profile_id is not null then
    update public.srv_points_wallets
    set available_points = available_points + v_tx.points_amount,
        pending_points = greatest(0, pending_points - v_tx.points_amount)
    where profile_id = v_tx.from_profile_id
      and role = 'customer';
  end if;

  return jsonb_build_object('success', true, 'cancelled', true);
end;
$$;

create or replace function public.admin_freeze_srv_wallet(
  p_wallet_id uuid,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.srv_points_wallets
  set frozen_points = frozen_points + available_points,
      available_points = 0
  where id = p_wallet_id;

  if not found then
    raise exception 'Wallet not found'
      using errcode = 'PT404';
  end if;

  return jsonb_build_object(
    'success', true,
    'frozen', true,
    'admin_note', p_admin_note
  );
end;
$$;

create or replace function public.admin_unfreeze_srv_wallet(
  p_wallet_id uuid,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.srv_points_wallets
  set available_points = available_points + frozen_points,
      frozen_points = 0
  where id = p_wallet_id;

  if not found then
    raise exception 'Wallet not found'
      using errcode = 'PT404';
  end if;

  return jsonb_build_object(
    'success', true,
    'unfrozen', true,
    'admin_note', p_admin_note
  );
end;
$$;

create or replace function public.admin_mark_srv_transaction_under_review(
  p_transaction_id uuid,
  p_risk_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.srv_points_transactions
  set status = 'under_review',
      risk_flag = true,
      risk_reason = p_risk_reason
  where id = p_transaction_id;

  if not found then
    raise exception 'Transaction not found'
      using errcode = 'PT404';
  end if;

  return jsonb_build_object('success', true);
end;
$$;

create or replace function public.admin_remove_campaign(
  p_campaign_id uuid,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.campaigns
  set status = 'removed',
      updated_at = now()
  where id = p_campaign_id;

  if not found then
    raise exception 'Campaign not found'
      using errcode = 'PT404';
  end if;

  return jsonb_build_object(
    'success', true,
    'campaign_id', p_campaign_id,
    'status', 'removed',
    'admin_note', p_admin_note
  );
end;
$$;

create or replace function public.admin_cancel_provider_promotion(
  p_promotion_id uuid,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_srv_admin_request() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.provider_promotions
  set status = 'cancelled'
  where id = p_promotion_id;

  if not found then
    raise exception 'Promotion not found'
      using errcode = 'PT404';
  end if;

  return jsonb_build_object(
    'success', true,
    'promotion_id', p_promotion_id,
    'status', 'cancelled',
    'admin_note', p_admin_note
  );
end;
$$;

grant execute on function public.admin_approve_srv_transaction(uuid, text)
  to authenticated, service_role;
grant execute on function public.admin_cancel_srv_transaction(uuid, text)
  to authenticated, service_role;
grant execute on function public.admin_freeze_srv_wallet(uuid, text)
  to authenticated, service_role;
grant execute on function public.admin_unfreeze_srv_wallet(uuid, text)
  to authenticated, service_role;
grant execute on function public.admin_mark_srv_transaction_under_review(uuid, text)
  to authenticated, service_role;
grant execute on function public.admin_remove_campaign(uuid, text)
  to authenticated, service_role;
grant execute on function public.admin_cancel_provider_promotion(uuid, text)
  to authenticated, service_role;
