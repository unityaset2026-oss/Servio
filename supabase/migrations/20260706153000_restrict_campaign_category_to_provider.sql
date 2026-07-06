-- Restrict provider campaigns to the provider's own service category.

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
  v_provider_category_id uuid;
  v_campaign_id uuid;
begin
  select pp.id, pp.category_id
    into v_provider_id, v_provider_category_id
  from public.provider_profiles pp
  where pp.profile_id = auth.uid();

  if not found then
    raise exception 'Provider profile not found'
      using errcode = 'PT404';
  end if;

  if p_category_id is null then
    p_category_id := v_provider_category_id;
  end if;

  if p_category_id is distinct from v_provider_category_id then
    raise exception 'Campaign category must match provider service category'
      using errcode = 'PT403';
  end if;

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
  v_provider_category_id uuid;
  v_campaign record;
  v_effective_category_id uuid;
  v_effective_start date;
  v_effective_end date;
begin
  select pp.id, pp.category_id
    into v_provider_id, v_provider_category_id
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

  if p_discount_rate is not null and (p_discount_rate < 0 or p_discount_rate > 100) then
    raise exception 'Discount rate must be between 0 and 100'
      using errcode = 'PT400';
  end if;

  v_effective_category_id := coalesce(p_category_id, v_campaign.category_id);
  if v_effective_category_id is distinct from v_provider_category_id then
    raise exception 'Campaign category must match provider service category'
      using errcode = 'PT403';
  end if;

  v_effective_start := coalesce(p_start_date, v_campaign.start_date);
  v_effective_end := coalesce(p_end_date, v_campaign.end_date);

  if v_effective_end < v_effective_start then
    raise exception 'End date cannot be before start date'
      using errcode = 'PT400';
  end if;

  if p_end_date is not null and p_end_date < current_date then
    raise exception 'End date cannot be in the past'
      using errcode = 'PT400';
  end if;

  update public.campaigns
  set
    title = coalesce(p_title, title),
    description = coalesce(p_description, description),
    discount_rate = coalesce(p_discount_rate, discount_rate),
    category_id = v_effective_category_id,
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

grant execute on function public.create_campaign(text, text, numeric, uuid, text, text[], text, text, date, date) to authenticated;
grant execute on function public.update_campaign(uuid, text, text, numeric, uuid, text, text[], text, text, date, date) to authenticated;
