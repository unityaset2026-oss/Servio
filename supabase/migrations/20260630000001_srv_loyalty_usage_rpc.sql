-- ============================================================================
-- SRV Loyalty Usage Tracking & Loyalty Reward Apply RPC
-- ============================================================================

-- ============================================================================
-- TABLE: srv_loyalty_usages
-- Tracks when a customer actually uses their loyalty reward on an offer
-- ============================================================================

create table if not exists public.srv_loyalty_usages (
  id uuid primary key default gen_random_uuid(),
  loyalty_reward_id uuid not null references public.srv_loyalty_rewards(id),
  job_id uuid references public.jobs(id),
  offer_id uuid references public.offers(id),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  discount_rate numeric(4,2) not null default 10.00,
  status text not null check (status in ('applied', 'cancelled', 'completed')) default 'applied',
  created_at timestamptz default now(),
  completed_at timestamptz
);

create index idx_srv_loyalty_usages_customer on public.srv_loyalty_usages(customer_id);
create index idx_srv_loyalty_usages_offer on public.srv_loyalty_usages(offer_id);
create index idx_srv_loyalty_usages_reward on public.srv_loyalty_usages(loyalty_reward_id);

-- Prevent duplicate usage of the same loyalty reward on the same offer
create unique index idx_srv_loyalty_one_usage_per_offer
on public.srv_loyalty_usages(loyalty_reward_id, offer_id)
where status = 'applied';

-- ============================================================================
-- RPC: apply_srv_loyalty_reward
-- Customer uses loyalty reward on an accepted offer
-- ============================================================================

create or replace function public.apply_srv_loyalty_reward(
  p_offer_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid;
  v_offer record;
  v_reward record;
  v_usage_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Authentication required'
      using errcode = 'PT401';
  end if;

  -- Fetch offer
  select o.* into v_offer
  from public.offers o
  where o.id = p_offer_id;

  if not found then
    raise exception 'Offer not found'
      using errcode = 'PT404';
  end if;

  -- Caller must be the job's customer
  if not exists (
    select 1 from public.jobs j
    where j.id = v_offer.job_id and j.customer_id = v_user_id
  ) then
    raise exception 'Only the job customer can apply a loyalty reward'
      using errcode = 'PT403';
  end if;

  -- Offer must be pending or accepted
  if v_offer.status not in ('pending', 'accepted') then
    raise exception 'Loyalty reward can only be applied to pending or accepted offers'
      using errcode = 'PT400';
  end if;

  -- Find active loyalty reward for this customer+provider pair
  select lr.* into v_reward
  from public.srv_loyalty_rewards lr
  where lr.customer_id = v_user_id
    and lr.provider_id = v_offer.provider_id
    and lr.reward_available = true;

  if not found then
    raise exception 'No loyalty reward available for this provider'
      using errcode = 'PT400';
  end if;

  -- Check reward not already used on this offer
  if exists (
    select 1 from public.srv_loyalty_usages lu
    where lu.loyalty_reward_id = v_reward.id
      and lu.offer_id = p_offer_id
      and lu.status = 'applied'
  ) then
    raise exception 'Loyalty reward already applied to this offer'
      using errcode = 'PT409';
  end if;

  -- Mark reward as used
  update public.srv_loyalty_rewards
  set reward_available = false,
      reward_used_at = now(),
      completed_count = 0,
      cycle_started_at = now(),
      updated_at = now()
  where id = v_reward.id;

  -- Create usage record
  insert into public.srv_loyalty_usages(
    loyalty_reward_id, job_id, offer_id,
    customer_id, provider_id, discount_rate, status
  ) values (
    v_reward.id, v_offer.job_id, p_offer_id,
    v_user_id, v_offer.provider_id, 10.00, 'applied'
  )
  returning id into v_usage_id;

  return jsonb_build_object(
    'success', true,
    'usage_id', v_usage_id,
    'discount_rate', 10.00,
    'message', 'Loyalty reward applied successfully'
  );
end;
$$;

-- ============================================================================
-- RPC: cancel_srv_loyalty_usage
-- Refunds loyalty reward if offer/job is cancelled
-- ============================================================================

create or replace function public.cancel_srv_loyalty_usage(
  p_offer_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_usage record;
begin
  select lu.* into v_usage
  from public.srv_loyalty_usages lu
  where lu.offer_id = p_offer_id and lu.status = 'applied';

  if not found then
    return jsonb_build_object('success', false, 'message', 'No active loyalty usage found');
  end if;

  -- Mark usage as cancelled
  update public.srv_loyalty_usages
  set status = 'cancelled'
  where id = v_usage.id;

  -- Restore the reward to available
  update public.srv_loyalty_rewards
  set reward_available = true,
      reward_used_at = null,
      completed_count = 5,
      updated_at = now()
  where id = v_usage.loyalty_reward_id;

  return jsonb_build_object(
    'success', true,
    'message', 'Loyalty usage cancelled and reward restored'
  );
end;
$$;

-- ============================================================================
-- TRIGGER: Complete loyalty usage on service completion
-- ============================================================================

create or replace function public.handle_loyalty_on_completion()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'completed' and new.completion_confirmed_at is not null
     and old.completion_confirmed_at is null then
    update public.srv_loyalty_usages
    set status = 'completed', completed_at = now()
    where job_id = new.job_id and status = 'applied';
  end if;
  return new;
end;
$$;

-- The trigger is added to appointments table (on_completion_confirmed_for_srv already exists;
-- extend it or add a separate trigger)
create trigger on_loyalty_completion_confirmed
  after update of completion_confirmed_at on public.appointments
  for each row
  when (new.completion_confirmed_at is not null and old.completion_confirmed_at is null)
  execute function public.handle_loyalty_on_completion();

-- ============================================================================
-- RLS: srv_loyalty_usages
-- ============================================================================

alter table public.srv_loyalty_usages enable row level security;

-- Customers can read own usages
create policy "Customers can read own loyalty usages"
on public.srv_loyalty_usages for select
using (
  customer_id = auth.uid()
);

-- Providers can read usages for their provider profile
create policy "Providers can read loyalty usages for their profile"
on public.srv_loyalty_usages for select
using (
  provider_id in (
    select id from public.provider_profiles where profile_id = auth.uid()
  )
);

-- Admin full access via service_role (handled by existing RLS)

-- ============================================================================
-- GRANT: Allow authenticated users to call apply_srv_loyalty_reward
-- ============================================================================

grant execute on function public.apply_srv_loyalty_reward(uuid) to authenticated;
grant execute on function public.cancel_srv_loyalty_usage(uuid) to authenticated;
