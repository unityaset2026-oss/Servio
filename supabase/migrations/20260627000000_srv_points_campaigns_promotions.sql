-- SRV Points System: Enums, Tables, Indexes, Triggers, RLS
-- Part of Faz 1: Database Migration

-- ============================================================================
-- ENUM TYPES
-- ============================================================================

create type public.srv_wallet_role as enum ('customer', 'provider');

create type public.srv_transaction_type as enum (
  'service_reward',
  'provider_satisfaction_bonus',
  'provider_dissatisfaction_penalty',
  'discount_transfer_hold',
  'discount_transfer_release',
  'discount_transfer_refund',
  'ad_spend',
  'campaign_boost',
  'refund',
  'admin_adjustment'
);

create type public.srv_transaction_status as enum (
  'approved',
  'pending',
  'under_review',
  'cancelled',
  'refunded'
);

create type public.campaign_status as enum (
  'draft',
  'pending_review',
  'active',
  'rejected',
  'paused',
  'expired',
  'removed'
);

create type public.provider_promotion_status as enum (
  'active',
  'expired',
  'cancelled',
  'under_review'
);

-- ============================================================================
-- SRV POINTS WALLETS
-- ============================================================================

create table public.srv_points_wallets (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id),
  provider_id uuid references public.provider_profiles(id),
  role public.srv_wallet_role not null,
  total_points int not null default 0 check (total_points >= 0),
  available_points int not null default 0 check (available_points >= 0),
  pending_points int not null default 0 check (pending_points >= 0),
  spent_points int not null default 0 check (spent_points >= 0),
  frozen_points int not null default 0 check (frozen_points >= 0),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Unique: one wallet per role per customer (profile_id) or provider (provider_id)
create unique index idx_srv_wallets_customer on public.srv_points_wallets(profile_id)
  where role = 'customer';

create unique index idx_srv_wallets_provider on public.srv_points_wallets(provider_id)
  where role = 'provider';

create index idx_srv_wallets_profile_id on public.srv_points_wallets(profile_id);

-- ============================================================================
-- SRV POINTS TRANSACTIONS
-- ============================================================================

create table public.srv_points_transactions (
  id uuid primary key default gen_random_uuid(),
  job_id uuid references public.jobs(id),
  appointment_id uuid references public.appointments(id),
  offer_id uuid references public.offers(id),
  from_profile_id uuid references public.profiles(id),
  to_profile_id uuid references public.profiles(id),
  from_provider_id uuid references public.provider_profiles(id),
  to_provider_id uuid references public.provider_profiles(id),
  transaction_type public.srv_transaction_type not null,
  points_amount int not null check (points_amount > 0),
  status public.srv_transaction_status not null default 'approved',
  risk_flag boolean not null default false,
  risk_reason text,
  admin_note text,
  created_by text not null default 'system',
  created_at timestamptz default now(),
  confirmed_at timestamptz
);

create index idx_srv_tx_job_id on public.srv_points_transactions(job_id);
create index idx_srv_tx_appointment_id on public.srv_points_transactions(appointment_id);
create index idx_srv_tx_from_profile on public.srv_points_transactions(from_profile_id);
create index idx_srv_tx_to_profile on public.srv_points_transactions(to_profile_id);
create index idx_srv_tx_from_provider on public.srv_points_transactions(from_provider_id);
create index idx_srv_tx_to_provider on public.srv_points_transactions(to_provider_id);
create index idx_srv_tx_type on public.srv_points_transactions(transaction_type);
create index idx_srv_tx_status on public.srv_points_transactions(status);
create index idx_srv_tx_risk on public.srv_points_transactions(risk_flag) where risk_flag = true;
create index idx_srv_tx_created_at on public.srv_points_transactions(created_at desc);

-- ============================================================================
-- SRV DISCOUNT REQUESTS
-- ============================================================================

create table public.srv_discount_requests (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id),
  offer_id uuid not null references public.offers(id),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  points_amount int not null check (points_amount = 40),
  discount_rate numeric(4,2) not null check (discount_rate = 10.00),
  status text not null check (status in ('pending', 'accepted', 'rejected', 'released', 'refunded', 'cancelled')) default 'pending',
  hold_transaction_id uuid references public.srv_points_transactions(id),
  created_at timestamptz default now(),
  responded_at timestamptz,
  released_at timestamptz
);

create index idx_srv_discount_job_id on public.srv_discount_requests(job_id);
create index idx_srv_discount_offer_id on public.srv_discount_requests(offer_id);
create index idx_srv_discount_customer_id on public.srv_discount_requests(customer_id);
create index idx_srv_discount_status on public.srv_discount_requests(status);

-- ============================================================================
-- SRV LOYALTY REWARDS
-- ============================================================================

create table public.srv_loyalty_rewards (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  completed_count int not null default 0 check (completed_count >= 0),
  reward_available boolean not null default false,
  reward_used_at timestamptz,
  cycle_started_at timestamptz default now(),
  updated_at timestamptz default now()
);

create unique index idx_srv_loyalty_customer_provider on public.srv_loyalty_rewards(customer_id, provider_id);
create index idx_srv_loyalty_customer on public.srv_loyalty_rewards(customer_id);

-- ============================================================================
-- CAMPAIGNS
-- ============================================================================

create table public.campaigns (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id),
  title text not null,
  description text,
  discount_rate numeric(4,2) not null,
  category_id uuid references public.categories(id),
  city text,
  districts text[],
  image_url text,
  terms text,
  start_date date not null,
  end_date date not null,
  status public.campaign_status not null default 'draft',
  is_boosted boolean not null default false,
  boost_start timestamptz,
  boost_end timestamptz,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index idx_campaigns_provider_id on public.campaigns(provider_id);
create index idx_campaigns_status on public.campaigns(status);
create index idx_campaigns_category on public.campaigns(category_id);
create index idx_campaigns_active_dates on public.campaigns(start_date, end_date)
  where status = 'active';
create index idx_campaigns_boosted on public.campaigns(is_boosted) where is_boosted = true;

-- ============================================================================
-- PROVIDER PROMOTIONS
-- ============================================================================

create table public.provider_promotions (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id),
  promotion_type text not null check (promotion_type in ('profile_boost', 'category_boost', 'campaign_boost', 'offer_highlight')),
  campaign_id uuid references public.campaigns(id),
  points_spent int not null check (points_spent > 0),
  start_time timestamptz not null default now(),
  end_time timestamptz not null,
  status public.provider_promotion_status not null default 'active',
  created_at timestamptz default now()
);

create index idx_promotions_provider_id on public.provider_promotions(provider_id);
create index idx_promotions_status on public.provider_promotions(status);
create index idx_promotions_active on public.provider_promotions(start_time, end_time)
  where status = 'active';

-- ============================================================================
-- APPOINTMENTS: Add completion confirmation fields for SRV trigger
-- ============================================================================

alter table public.appointments
  add column completion_confirmed_by uuid references public.profiles(id),
  add column completion_confirmed_at timestamptz;

-- ============================================================================
-- TRIGGERS
-- ============================================================================

create trigger update_srv_wallets_updated_at before update on public.srv_points_wallets
  for each row execute function public.update_updated_at_column();

create trigger update_srv_loyalty_rewards_updated_at before update on public.srv_loyalty_rewards
  for each row execute function public.update_updated_at_column();

create trigger update_campaigns_updated_at before update on public.campaigns
  for each row execute function public.update_updated_at_column();

-- Auto-create wallet on profile insert
create or replace function public.create_srv_wallet_for_new_profile()
returns trigger as $$
begin
  insert into public.srv_points_wallets(profile_id, role)
  values (new.id, 'customer');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_profile_created_srv_wallet after insert on public.profiles
  for each row execute function public.create_srv_wallet_for_new_profile();

-- Auto-create provider wallet when provider profile is created
create or replace function public.create_srv_wallet_for_new_provider()
returns trigger as $$
begin
  insert into public.srv_points_wallets(profile_id, provider_id, role)
  values (new.profile_id, new.id, 'provider');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_provider_profile_created_srv_wallet after insert on public.provider_profiles
  for each row execute function public.create_srv_wallet_for_new_provider();

-- ============================================================================
-- RPC: confirm_service_completion
-- ============================================================================

create or replace function public.confirm_service_completion(
  p_job_id uuid,
  p_appointment_id uuid,
  p_satisfaction text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_customer_id uuid;
  v_provider_id uuid;
  v_appointment_status text;
  v_already_confirmed boolean;
  v_customer_wallet_id uuid;
  v_provider_wallet_id uuid;
  v_customer_tx_id uuid;
  v_provider_tx_id uuid;
  v_satisfaction text;
begin
  -- Validate satisfaction value
  if p_satisfaction not in ('satisfied', 'neutral', 'dissatisfied') then
    raise exception 'Invalid satisfaction value: %', p_satisfaction
      using errcode = 'PT400';
  end if;

  -- Get appointment and validate
  select a.status, a.customer_id, a.provider_id, a.completion_confirmed_at
  into v_appointment_status, v_customer_id, v_provider_id, v_already_confirmed
  from public.appointments a
  where a.id = p_appointment_id
    and a.job_id = p_job_id;

  if not found then
    raise exception 'Appointment not found for this job'
      using errcode = 'PT404';
  end if;

  -- Only the customer of the job can confirm
  if v_customer_id != auth.uid() then
    raise exception 'Only the customer can confirm completion'
      using errcode = 'PT403';
  end if;

  -- Appointment must be completed
  if v_appointment_status != 'completed' then
    raise exception 'Appointment is not yet completed'
      using errcode = 'PT409';
  end if;

  -- Already confirmed
  if v_already_confirmed is not null then
    raise exception 'Service completion already confirmed'
      using errcode = 'PT409';
  end if;

  -- Check for active disputes/refunds (future: when dispute system is active)
  -- For MVP, skip this check

  -- Mark appointment as confirmed
  update public.appointments
  set completion_confirmed_by = auth.uid(),
      completion_confirmed_at = now()
  where id = p_appointment_id;

  -- Get customer wallet
  select id into v_customer_wallet_id
  from public.srv_points_wallets
  where profile_id = v_customer_id and role = 'customer';

  -- Customer: +10 SRV (service_reward)
  if v_customer_wallet_id is not null then
    insert into public.srv_points_transactions(
      job_id, appointment_id, to_profile_id, transaction_type, points_amount, status, created_by, confirmed_at
    ) values (
      p_job_id, p_appointment_id, v_customer_id,
      'service_reward', 10, 'approved', 'system', now()
    ) returning id into v_customer_tx_id;

    update public.srv_points_wallets
    set total_points = total_points + 10,
        available_points = available_points + 10
    where id = v_customer_wallet_id;
  end if;

  -- Provider: satisfaction-based SRV
  -- Get provider wallet via profile_id (provider profile's owner)
  select w.id into v_provider_wallet_id
  from public.srv_points_wallets w
  where w.provider_id = v_provider_id and w.role = 'provider';

  if v_provider_wallet_id is not null then
    case p_satisfaction
      when 'satisfied' then
        -- Provider: +5 SRV
        insert into public.srv_points_transactions(
          job_id, appointment_id, to_provider_id, transaction_type, points_amount, status, created_by, confirmed_at
        ) values (
          p_job_id, p_appointment_id, v_provider_id,
          'provider_satisfaction_bonus', 5, 'approved', 'system', now()
        );

        update public.srv_points_wallets
        set total_points = total_points + 5,
            available_points = available_points + 5
        where id = v_provider_wallet_id;

      when 'neutral' then
        -- No points change, but record audit event (0-point transaction for tracking)
        -- Not inserting a 0-point entry since check constraint requires > 0
        null;

      when 'dissatisfied' then
        -- Provider: -5 SRV (only deducted down to 0 available)
        insert into public.srv_points_transactions(
          job_id, appointment_id, from_provider_id, transaction_type, points_amount, status, created_by, confirmed_at
        ) values (
          p_job_id, p_appointment_id, v_provider_id,
          'provider_dissatisfaction_penalty', 5, 'approved', 'system', now()
        );

        update public.srv_points_wallets
        set available_points = greatest(0, available_points - 5),
            spent_points = spent_points + least(5, available_points)
        where id = v_provider_wallet_id;

      else
        raise exception 'Unexpected satisfaction value'
          using errcode = 'PT500';
    end case;
  end if;

  -- Update loyalty tracker
  perform public.update_srv_loyalty_after_completion(v_customer_id, v_provider_id);

  return jsonb_build_object(
    'success', true,
    'customer_points_earned', 10,
    'provider_satisfaction', p_satisfaction
  );
end;
$$;

-- ============================================================================
-- RPC: update_srv_loyalty_after_completion (internal, called from confirm_service_completion)
-- ============================================================================

create or replace function public.update_srv_loyalty_after_completion(
  p_customer_id uuid,
  p_provider_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_reward_id uuid;
  v_completed_count int;
  v_reward_available boolean;
begin
  -- Upsert loyalty record
  insert into public.srv_loyalty_rewards(customer_id, provider_id, completed_count, cycle_started_at)
  values (p_customer_id, p_provider_id, 1, now())
  on conflict (customer_id, provider_id) do update
  set completed_count = public.srv_loyalty_rewards.completed_count + 1,
      updated_at = now()
  returning id, completed_count, reward_available into v_reward_id, v_completed_count, v_reward_available;

  -- Check if reward should be activated (every multiple of 5 completions)
  if v_completed_count >= 5 and v_completed_count % 5 = 0 then
    -- Reset the reward for the new cycle
    update public.srv_loyalty_rewards
    set reward_available = true,
        updated_at = now()
    where id = v_reward_id;
  end if;

  -- If reward was used, cycle already reset by the consuming RPC
end;
$$;

-- ============================================================================
-- RPC: request_srv_discount
-- ============================================================================

create or replace function public.request_srv_discount(
  p_offer_id uuid,
  p_points_amount int default 40
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_offer record;
  v_customer_id uuid;
  v_customer_wallet_id uuid;
  v_hold_tx_id uuid;
  v_discount_request_id uuid;
begin
  -- Get offer and validate
  select o.id, o.job_id, o.provider_id, o.status, j.customer_id
  into v_offer
  from public.offers o
  join public.jobs j on j.id = o.job_id
  where o.id = p_offer_id;

  if not found then
    raise exception 'Offer not found'
      using errcode = 'PT404';
  end if;

  -- Only the customer of the job can request discount
  if v_offer.customer_id != auth.uid() then
    raise exception 'Only the job customer can request a discount'
      using errcode = 'PT403';
  end if;

  -- Offer must be in a valid state (pending or accepted)
  if v_offer.status not in ('pending', 'accepted') then
    raise exception 'Offer is not in a valid state for discount request'
      using errcode = 'PT409';
  end if;

  -- Check customer wallet balance
  select id into v_customer_wallet_id
  from public.srv_points_wallets
  where profile_id = auth.uid() and role = 'customer';

  if not found then
    raise exception 'Customer wallet not found'
      using errcode = 'PT404';
  end if;

  -- Verify sufficient available points
  if (select available_points from public.srv_points_wallets where id = v_customer_wallet_id) < p_points_amount then
    raise exception 'Insufficient SRV points. Required: %, Available: %', p_points_amount,
      (select available_points from public.srv_points_wallets where id = v_customer_wallet_id)
      using errcode = 'PT402';
  end if;

  -- Create hold transaction (pending status)
  insert into public.srv_points_transactions(
    job_id, offer_id, from_profile_id, transaction_type, points_amount, status, created_by
  ) values (
    v_offer.job_id, p_offer_id, auth.uid(),
    'discount_transfer_hold', p_points_amount, 'pending', 'system'
  ) returning id into v_hold_tx_id;

  -- Deduct from available, add to pending
  update public.srv_points_wallets
  set available_points = available_points - p_points_amount,
      pending_points = pending_points + p_points_amount
  where id = v_customer_wallet_id;

  -- Create discount request
  insert into public.srv_discount_requests(
    job_id, offer_id, customer_id, provider_id, points_amount, discount_rate, hold_transaction_id
  ) values (
    v_offer.job_id, p_offer_id, auth.uid(), v_offer.provider_id,
    p_points_amount, 10.00, v_hold_tx_id
  ) returning id into v_discount_request_id;

  return jsonb_build_object(
    'success', true,
    'discount_request_id', v_discount_request_id,
    'points_held', p_points_amount,
    'discount_rate', 10.00
  );
end;
$$;

-- ============================================================================
-- RPC: respond_srv_discount_request
-- ============================================================================

create or replace function public.respond_srv_discount_request(
  p_discount_request_id uuid,
  p_accept boolean
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request record;
  v_provider_profile_id uuid;
  v_tx_id uuid;
begin
  -- Get discount request with provider info
  select dr.*, pp.profile_id as provider_owner_id
  into v_request
  from public.srv_discount_requests dr
  join public.provider_profiles pp on pp.id = dr.provider_id
  where dr.id = p_discount_request_id;

  if not found then
    raise exception 'Discount request not found'
      using errcode = 'PT404';
  end if;

  -- Verify the caller is the provider owner
  if v_request.provider_owner_id != auth.uid() then
    raise exception 'Only the provider can respond to this request'
      using errcode = 'PT403';
  end if;

  -- Request must be pending
  if v_request.status != 'pending' then
    raise exception 'Discount request is no longer pending'
      using errcode = 'PT409';
  end if;

  if p_accept then
    -- Accept: mark request as accepted, hold continues
    update public.srv_discount_requests
    set status = 'accepted', responded_at = now()
    where id = p_discount_request_id;

    return jsonb_build_object('success', true, 'accepted', true);
  else
    -- Reject: refund the hold
    -- Update hold transaction to cancelled
    update public.srv_points_transactions
    set status = 'cancelled'
    where id = v_request.hold_transaction_id;

    -- Return points to customer available balance
    update public.srv_points_wallets
    set available_points = available_points + v_request.points_amount,
        pending_points = pending_points - v_request.points_amount
    where profile_id = v_request.customer_id and role = 'customer';

    -- Mark request as rejected
    update public.srv_discount_requests
    set status = 'rejected', responded_at = now()
    where id = p_discount_request_id;

    return jsonb_build_object('success', true, 'accepted', false, 'refunded', true);
  end if;
end;
$$;

-- ============================================================================
-- RPC: release_srv_discount_transfer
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
begin
  -- Find accepted discount request for this job
  select dr.* into v_request
  from public.srv_discount_requests dr
  where dr.job_id = p_job_id and dr.status = 'accepted';

  if not found then
    -- No discount request to release, that's OK
    return;
  end if;

  -- Update hold transaction to approved
  update public.srv_points_transactions
  set status = 'approved', transaction_type = 'discount_transfer_release',
      to_provider_id = v_request.provider_id, confirmed_at = now()
  where id = v_request.hold_transaction_id;

  -- Move points from customer pending to provider available
  update public.srv_points_wallets
  set pending_points = pending_points - v_request.points_amount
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
-- RPC: refund_srv_discount_transfer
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
begin
  -- Find accepted or released discount request for this job
  select dr.* into v_request
  from public.srv_discount_requests dr
  where dr.job_id = p_job_id and dr.status in ('accepted', 'released');

  if not found then
    return;
  end if;

  -- Update transaction to refunded
  update public.srv_points_transactions
  set status = 'refunded'
  where id = v_request.hold_transaction_id;

  -- If was released, take back from provider
  if v_request.status = 'released' then
    update public.srv_points_wallets
    set available_points = greatest(0, available_points - v_request.points_amount),
        spent_points = spent_points + least(v_request.points_amount, available_points)
    where provider_id = v_request.provider_id and role = 'provider';
  end if;

  -- Return points to customer (from pending or fresh)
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

-- ============================================================================
-- RPC: purchase_provider_promotion
-- ============================================================================

create or replace function public.purchase_provider_promotion(
  p_promotion_type text,
  p_campaign_id uuid default null,
  p_days int default 1
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider_id uuid;
  v_wallet_id uuid;
  v_points_spent int;
  v_active_promotion_id uuid;
  v_promotion_id uuid;
  v_tx_id uuid;
begin
  -- Get provider id from auth
  select pp.id into v_provider_id
  from public.provider_profiles pp
  where pp.profile_id = auth.uid();

  if not found then
    raise exception 'Provider profile not found'
      using errcode = 'PT404';
  end if;

  -- Validate promotion type
  if p_promotion_type not in ('profile_boost', 'category_boost', 'campaign_boost', 'offer_highlight') then
    raise exception 'Invalid promotion type: %', p_promotion_type
      using errcode = 'PT400';
  end if;

  -- Calculate cost: 20 SRV per day
  v_points_spent := p_days * 20;

  -- Get wallet (use separate variable to avoid overwriting v_points_spent)
  select id into v_wallet_id
  from public.srv_points_wallets
  where provider_id = v_provider_id and role = 'provider';

  if not found then
    raise exception 'Provider wallet not found'
      using errcode = 'PT404';
  end if;

  -- Check balance
  if (select available_points from public.srv_points_wallets where id = v_wallet_id) < v_points_spent then
    raise exception 'Insufficient SRV points. Required: %, Available: %', v_points_spent,
      (select available_points from public.srv_points_wallets where id = v_wallet_id)
      using errcode = 'PT402';
  end if;

  -- Check for existing active promotion and extend it
  select id into v_active_promotion_id
  from public.provider_promotions
  where provider_id = v_provider_id
    and status = 'active'
    and promotion_type = p_promotion_type
  limit 1;

  if v_active_promotion_id is not null then
    -- Extend the existing promotion
    update public.provider_promotions
    set end_time = end_time + (p_days || ' days')::interval,
        points_spent = points_spent + v_points_spent
    where id = v_active_promotion_id
    returning id into v_promotion_id;
  else
    -- Create new promotion
    insert into public.provider_promotions(
      provider_id, promotion_type, campaign_id, points_spent,
      start_time, end_time, status
    ) values (
      v_provider_id, p_promotion_type, p_campaign_id, v_points_spent,
      now(), now() + (p_days || ' days')::interval, 'active'
    ) returning id into v_promotion_id;
  end if;

  -- Deduct from wallet
  update public.srv_points_wallets
  set available_points = available_points - v_points_spent,
      spent_points = spent_points + v_points_spent
  where id = v_wallet_id;

  -- Create transaction record
  insert into public.srv_points_transactions(
    from_provider_id, transaction_type, points_amount, status, created_by, confirmed_at
  ) values (
    v_provider_id,
    case when p_promotion_type = 'campaign_boost' then 'campaign_boost' else 'ad_spend' end,
    v_points_spent, 'approved', 'system', now()
  ) returning id into v_tx_id;

  return jsonb_build_object(
    'success', true,
    'promotion_id', v_promotion_id,
    'points_spent', v_points_spent,
    'extended', v_active_promotion_id is not null
  );
end;
$$;

-- ============================================================================
-- RPC: create_campaign
-- ============================================================================

create or replace function public.create_campaign(
  p_title text,
  p_description text default null,
  p_discount_rate numeric default 10.00,
  p_category_id uuid default null,
  p_city text default null,
  p_districts text[] default null,
  p_image_url text default null,
  p_terms text default null,
  p_start_date date default null,
  p_end_date date default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider_id uuid;
  v_campaign_id uuid;
begin
  -- Get provider id
  select pp.id into v_provider_id
  from public.provider_profiles pp
  where pp.profile_id = auth.uid();

  if not found then
    raise exception 'Provider profile not found'
      using errcode = 'PT404';
  end if;

  -- Validate dates
  if p_start_date is null or p_end_date is null then
    raise exception 'Start and end dates are required'
      using errcode = 'PT400';
  end if;

  if p_end_date < p_start_date then
    raise exception 'End date cannot be before start date'
      using errcode = 'PT400';
  end if;

  if p_end_date < current_date then
    raise exception 'End date cannot be in the past'
      using errcode = 'PT400';
  end if;

  -- Create campaign (auto-active for MVP)
  insert into public.campaigns(
    provider_id, title, description, discount_rate, category_id,
    city, districts, image_url, terms, start_date, end_date, status
  ) values (
    v_provider_id, p_title, p_description, p_discount_rate, p_category_id,
    p_city, p_districts, p_image_url, p_terms, p_start_date, p_end_date, 'active'
  ) returning id into v_campaign_id;

  return jsonb_build_object(
    'success', true,
    'campaign_id', v_campaign_id
  );
end;
$$;

-- ============================================================================
-- RPC: boost_campaign_with_srv
-- ============================================================================

create or replace function public.boost_campaign_with_srv(
  p_campaign_id uuid,
  p_days int default 1
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider_id uuid;
  v_campaign record;
  v_wallet_id uuid;
  v_points_spent int;
  v_tx_id uuid;
begin
  -- Get provider id
  select pp.id into v_provider_id
  from public.provider_profiles pp
  where pp.profile_id = auth.uid();

  if not found then
    raise exception 'Provider profile not found'
      using errcode = 'PT404';
  end if;

  -- Get campaign and verify ownership
  select c.* into v_campaign
  from public.campaigns c
  where c.id = p_campaign_id;

  if not found then
    raise exception 'Campaign not found'
      using errcode = 'PT404';
  end if;

  if v_campaign.provider_id != v_provider_id then
    raise exception 'Only the campaign owner can boost it'
      using errcode = 'PT403';
  end if;

  if v_campaign.status != 'active' then
    raise exception 'Only active campaigns can be boosted'
      using errcode = 'PT409';
  end if;

  -- Calculate cost
  v_points_spent := p_days * 20;

  -- Get wallet (use separate variable to avoid overwriting v_points_spent)
  select id into v_wallet_id
  from public.srv_points_wallets
  where provider_id = v_provider_id and role = 'provider';

  -- Check balance
  if (select available_points from public.srv_points_wallets where id = v_wallet_id) < v_points_spent then
    raise exception 'Insufficient SRV points. Required: %, Available: %', v_points_spent,
      (select available_points from public.srv_points_wallets where id = v_wallet_id)
      using errcode = 'PT402';
  end if;

  -- If already boosted, extend
  if v_campaign.is_boosted and v_campaign.boost_end is not null and v_campaign.boost_end > now() then
    update public.campaigns
    set boost_end = boost_end + (p_days || ' days')::interval,
        updated_at = now()
    where id = p_campaign_id;
  else
    update public.campaigns
    set is_boosted = true,
        boost_start = now(),
        boost_end = now() + (p_days || ' days')::interval,
        updated_at = now()
    where id = p_campaign_id;
  end if;

  -- Deduct from wallet
  update public.srv_points_wallets
  set available_points = available_points - v_points_spent,
      spent_points = spent_points + v_points_spent
  where id = v_wallet_id;

  -- Create transaction
  insert into public.srv_points_transactions(
    from_provider_id, transaction_type, points_amount, status, created_by, confirmed_at
  ) values (
    v_provider_id, 'campaign_boost', v_points_spent, 'approved', 'system', now()
  ) returning id into v_tx_id;

  return jsonb_build_object(
    'success', true,
    'campaign_id', p_campaign_id,
    'points_spent', v_points_spent
  );
end;
$$;

-- ============================================================================
-- RPC: evaluate_srv_transaction_risk
-- ============================================================================

create or replace function public.evaluate_srv_transaction_risk(
  p_transaction_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tx record;
  v_recent_count int;
  v_is_suspicious boolean := false;
  v_risk_reasons text[] := '{}';
begin
  select * into v_tx
  from public.srv_points_transactions
  where id = p_transaction_id;

  if not found then
    raise exception 'Transaction not found'
      using errcode = 'PT404';
  end if;

  -- Rule 1: Same customer sent 3+ SRV transfers to same provider in 30 days
  if v_tx.transaction_type = 'discount_transfer_hold' then
    select count(*) into v_recent_count
    from public.srv_points_transactions
    where from_profile_id = v_tx.from_profile_id
      and transaction_type = 'discount_transfer_hold'
      and created_at > now() - interval '30 days';

    if v_recent_count > 3 then
      v_is_suspicious := true;
      v_risk_reasons := array_append(v_risk_reasons, 'Excessive transfers to same provider in 30 days');
    end if;
  end if;

  -- Rule 2: Many new accounts sending SRV to same provider (check last 7 days)
  if v_tx.transaction_type = 'discount_transfer_release' then
    select count(*) into v_recent_count
    from public.srv_points_transactions t
    join public.profiles p on p.id = t.from_profile_id
    where t.to_provider_id = v_tx.to_provider_id
      and t.transaction_type = 'discount_transfer_release'
      and t.created_at > now() - interval '7 days'
      and p.created_at > now() - interval '30 days';

    if v_recent_count > 5 then
      v_is_suspicious := true;
      v_risk_reasons := array_append(v_risk_reasons, 'High volume of new-account transfers to same provider');
    end if;
  end if;

  if v_is_suspicious then
    update public.srv_points_transactions
    set status = 'under_review', risk_flag = true,
        risk_reason = array_to_string(v_risk_reasons, '; ')
    where id = p_transaction_id;
  end if;

  return jsonb_build_object(
    'is_suspicious', v_is_suspicious,
    'risk_reasons', v_risk_reasons
  );
end;
$$;

-- ============================================================================
-- RPC: admin_approve_srv_transaction
-- ============================================================================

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
  -- Admin-only check
  if not exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  ) then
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

  -- Approve and credit points
  update public.srv_points_transactions
  set status = 'approved', risk_flag = false, admin_note = p_admin_note, confirmed_at = now()
  where id = p_transaction_id;

  -- Credit points based on transaction type
  if v_tx.transaction_type in ('service_reward', 'provider_satisfaction_bonus') then
    if v_tx.to_profile_id is not null then
      select id into v_wallet_id
      from public.srv_points_wallets
      where profile_id = v_tx.to_profile_id and role = 'customer';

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
      where provider_id = v_tx.to_provider_id and role = 'provider';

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

-- ============================================================================
-- RPC: admin_cancel_srv_transaction
-- ============================================================================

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
  if not exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  ) then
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
  set status = 'cancelled', admin_note = p_admin_note
  where id = p_transaction_id;

  -- Refund hold points if applicable
  if v_tx.transaction_type = 'discount_transfer_hold' and v_tx.from_profile_id is not null then
    update public.srv_points_wallets
    set available_points = available_points + v_tx.points_amount,
        pending_points = greatest(0, pending_points - v_tx.points_amount)
    where profile_id = v_tx.from_profile_id and role = 'customer';
  end if;

  return jsonb_build_object('success', true, 'cancelled', true);
end;
$$;

-- ============================================================================
-- RPC: admin_freeze_srv_wallet / admin_unfreeze_srv_wallet
-- ============================================================================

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
  if not exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  ) then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.srv_points_wallets
  set frozen_points = frozen_points + available_points,
      available_points = 0
  where id = p_wallet_id;

  return jsonb_build_object('success', true, 'frozen', true);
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
  if not exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  ) then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.srv_points_wallets
  set available_points = available_points + frozen_points,
      frozen_points = 0
  where id = p_wallet_id;

  return jsonb_build_object('success', true, 'unfrozen', true);
end;
$$;

-- ============================================================================
-- RPC: mark_srv_transaction_under_review
-- ============================================================================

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
  if not exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  ) then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  update public.srv_points_transactions
  set status = 'under_review', risk_flag = true, risk_reason = p_risk_reason
  where id = p_transaction_id;

  return jsonb_build_object('success', true);
end;
$$;

-- ============================================================================
-- SCHEDULED JOB: expire_campaigns (can be run via pg_cron or manual)
-- ============================================================================

create or replace function public.expire_campaigns()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.campaigns
  set status = 'expired'
  where status = 'active'
    and end_date < current_date;
end;
$$;

-- ============================================================================
-- SCHEDULED JOB: expire_provider_promotions
-- ============================================================================

create or replace function public.expire_provider_promotions()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.provider_promotions
  set status = 'expired'
  where status = 'active'
    and end_time < now();
end;
$$;

-- ============================================================================
-- RPC: release SRT discount on completion (trigger wrapper)
-- ============================================================================

create or replace function public.handle_service_completion_for_srv()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- When appointment is marked completed AND confirmed, release any pending SRV discount
  if new.status = 'completed' and new.completion_confirmed_at is not null then
    perform public.release_srv_discount_transfer(new.job_id);
  end if;
  return new;
end;
$$;

create trigger on_appointment_confirmed_for_srv
  after update of completion_confirmed_at on public.appointments
  for each row
  when (new.completion_confirmed_at is not null and old.completion_confirmed_at is null)
  execute function public.handle_service_completion_for_srv();
