-- ============================================================================
-- Campaign → Job linkage + Admin SRV adjustments
-- ============================================================================

-- ============================================================================
-- Add campaign_id to jobs table
-- ============================================================================

alter table public.jobs
add column if not exists campaign_id uuid references public.campaigns(id);

create index if not exists idx_jobs_campaign_id on public.jobs(campaign_id);

-- ============================================================================
-- RPC: admin_adjust_srv_wallet
-- Admin manually adds or removes SRV points with mandatory note
-- ============================================================================

create or replace function public.admin_adjust_srv_wallet(
  p_profile_id uuid default null,
  p_provider_id uuid default null,
  p_points_amount int default 0,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_wallet_id uuid;
  v_new_available int;
  v_is_admin boolean;
  v_tx_id uuid;
begin
  -- Admin check
  select (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin' into v_is_admin;
  if not v_is_admin then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  if p_admin_note is null or trim(p_admin_note) = '' then
    raise exception 'Admin note is required for wallet adjustment'
      using errcode = 'PT400';
  end if;

  -- Must specify either profile_id or provider_id
  if p_profile_id is null and p_provider_id is null then
    raise exception 'Either p_profile_id or p_provider_id must be provided'
      using errcode = 'PT400';
  end if;

  if p_points_amount = 0 then
    raise exception 'Points amount cannot be zero'
      using errcode = 'PT400';
  end if;

  -- Find wallet
  if p_profile_id is not null then
    select id into v_wallet_id
    from public.srv_points_wallets
    where profile_id = p_profile_id and role = 'customer';
  else
    select id into v_wallet_id
    from public.srv_points_wallets
    where provider_id = p_provider_id and role = 'provider';
  end if;

  if v_wallet_id is null then
    raise exception 'Wallet not found'
      using errcode = 'PT404';
  end if;

  -- Adjust wallet
  if p_points_amount > 0 then
    update public.srv_points_wallets
    set total_points = total_points + p_points_amount,
        available_points = available_points + p_points_amount,
        updated_at = now()
    where id = v_wallet_id
    returning available_points into v_new_available;
  else
    update public.srv_points_wallets
    set available_points = greatest(0, available_points + p_points_amount),
        total_points = total_points + p_points_amount,
        updated_at = now()
    where id = v_wallet_id
    returning available_points into v_new_available;
  end if;

  -- Record transaction
  insert into public.srv_points_transactions(
    from_profile_id, from_provider_id, to_profile_id, to_provider_id,
    transaction_type, points_amount, status, admin_note, created_by, confirmed_at
  ) values (
    case when p_points_amount < 0 then p_profile_id else null end,
    case when p_points_amount < 0 then p_provider_id else null end,
    case when p_points_amount > 0 then p_profile_id else null end,
    case when p_points_amount > 0 then p_provider_id else null end,
    'admin_adjustment', abs(p_points_amount), 'approved', p_admin_note, 'admin', now()
  )
  returning id into v_tx_id;

  return jsonb_build_object(
    'success', true,
    'transaction_id', v_tx_id,
    'new_available', v_new_available,
    'message', 'Wallet adjusted successfully'
  );
end;
$$;

-- ============================================================================
-- Grant admin RPCs to authenticated (gated internally)
-- ============================================================================

grant execute on function public.admin_adjust_srv_wallet(uuid, uuid, int, text) to authenticated;

-- ============================================================================
-- Update create_job RPC to handle campaign_id
-- ============================================================================

create or replace function public.create_job(payload jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  result jsonb;
begin
  insert into public.jobs (
    customer_id, category_id, title, description,
    is_urgent, city, district, address,
    latitude, longitude,
    budget_min, budget_max, preferred_date, image_urls,
    emergency_radius_km, live_location_enabled, campaign_id
  )
  values (
    auth.uid(),
    (payload->>'category_id')::uuid,
    payload->>'title',
    nullif(payload->>'description', ''),
    (payload->>'is_urgent')::boolean,
    nullif(payload->>'city', ''),
    nullif(payload->>'district', ''),
    nullif(payload->>'address', ''),
    case when payload->>'latitude' is not null then (payload->>'latitude')::double precision end,
    case when payload->>'longitude' is not null then (payload->>'longitude')::double precision end,
    case when payload->>'budget_min' is not null then (payload->>'budget_min')::numeric end,
    case when payload->>'budget_max' is not null then (payload->>'budget_max')::numeric end,
    case when payload->>'preferred_date' is not null then (payload->>'preferred_date')::date end,
    case
      when payload ? 'image_urls'
       and jsonb_typeof(payload->'image_urls') = 'array'
      then array(select jsonb_array_elements_text(payload->'image_urls'))
      else '{}'
    end,
    case when payload->>'emergency_radius_km' is not null then (payload->>'emergency_radius_km')::numeric end,
    coalesce((payload->>'live_location_enabled')::boolean, false),
    case when payload->>'campaign_id' is not null then (payload->>'campaign_id')::uuid end
  )
  returning row_to_json(jobs.*) into result;

  return result;
end;
$$;

grant execute on function public.create_job(jsonb) to authenticated;
