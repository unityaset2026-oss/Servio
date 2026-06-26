-- SRV Points: Remove direct client INSERT/UPDATE on campaigns.
-- All campaign mutations must go through RPCs with server-side ownership checks.
-- This prevents providers from bypassing SRV spend for boost, manipulating status,
-- or changing admin-controlled fields.

-- ============================================================================
-- Drop provider direct-access policies (keep SELECT only for client reads)
-- ============================================================================

drop policy if exists "Provider can create campaigns" on public.campaigns;
drop policy if exists "Provider can update own campaigns" on public.campaigns;

-- ============================================================================
-- Revoke authenticated INSERT only; keep UPDATE (RLS admin policy handles provider blocking)
-- Providers cannot INSERT because they have no INSERT policy.
-- Providers cannot UPDATE because "Provider can update own campaigns" policy was dropped above.
-- Admins still have UPDATE via "Admin can update any campaign" policy, which needs
-- the table-level grant to reach the RLS layer.
revoke insert on public.campaigns from authenticated;

-- ============================================================================
-- RPC: pause_campaign (provider-owner only)
-- ============================================================================

create or replace function public.pause_campaign(
  p_campaign_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_provider_id uuid;
  v_campaign record;
begin
  select pp.id into v_provider_id
  from public.provider_profiles pp
  where pp.profile_id = auth.uid();

  if not found then
    raise exception 'Provider profile not found'
      using errcode = 'PT404';
  end if;

  select * into v_campaign
  from public.campaigns
  where id = p_campaign_id;

  if not found then
    raise exception 'Campaign not found'
      using errcode = 'PT404';
  end if;

  if v_campaign.provider_id != v_provider_id then
    raise exception 'Only the campaign owner can pause it'
      using errcode = 'PT403';
  end if;

  if v_campaign.status != 'active' then
    raise exception 'Only active campaigns can be paused'
      using errcode = 'PT409';
  end if;

  update public.campaigns
  set status = 'paused', updated_at = now()
  where id = p_campaign_id;

  return jsonb_build_object('success', true);
end;
$$;

-- ============================================================================
-- RPC: update_campaign (provider-owner only, metadata-only fields)
-- ============================================================================

create or replace function public.update_campaign(
  p_campaign_id uuid,
  p_title text default null,
  p_description text default null,
  p_discount_rate numeric default null,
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
  v_campaign record;
begin
  select pp.id into v_provider_id
  from public.provider_profiles pp
  where pp.profile_id = auth.uid();

  if not found then
    raise exception 'Provider profile not found'
      using errcode = 'PT404';
  end if;

  select * into v_campaign
  from public.campaigns
  where id = p_campaign_id;

  if not found then
    raise exception 'Campaign not found'
      using errcode = 'PT404';
  end if;

  if v_campaign.provider_id != v_provider_id then
    raise exception 'Only the campaign owner can update it'
      using errcode = 'PT403';
  end if;

  -- Validate discount rate range
  if p_discount_rate is not null and (p_discount_rate < 0 or p_discount_rate > 100) then
    raise exception 'Discount rate must be between 0 and 100'
      using errcode = 'PT400';
  end if;

  -- Resolve effective dates
  declare
    v_effective_start date := coalesce(p_start_date, v_campaign.start_date);
    v_effective_end date := coalesce(p_end_date, v_campaign.end_date);
  begin
    if v_effective_end < v_effective_start then
      raise exception 'End date cannot be before start date'
        using errcode = 'PT400';
    end if;

    if p_end_date is not null and p_end_date < current_date then
      raise exception 'End date cannot be in the past'
        using errcode = 'PT400';
    end if;
  end;

  -- Only allow updates to metadata fields — status, is_boosted, boost_*
  -- are controlled exclusively by other RPCs (boost_campaign_with_srv,
  -- pause_campaign, admin force-remove).
  update public.campaigns
  set
    title = coalesce(p_title, title),
    description = coalesce(p_description, description),
    discount_rate = coalesce(p_discount_rate, discount_rate),
    category_id = coalesce(p_category_id, category_id),
    city = coalesce(p_city, city),
    districts = coalesce(p_districts, districts),
    image_url = coalesce(p_image_url, image_url),
    terms = coalesce(p_terms, terms),
    start_date = coalesce(p_start_date, start_date),
    end_date = coalesce(p_end_date, end_date),
    updated_at = now()
  where id = p_campaign_id;

  return jsonb_build_object('success', true);
end;
$$;

-- ============================================================================
-- Grant execute to authenticated
-- ============================================================================

grant execute on function public.pause_campaign(uuid) to authenticated;
grant execute on function public.update_campaign(uuid, text, text, numeric, uuid, text, text[], text, text, date, date) to authenticated;
