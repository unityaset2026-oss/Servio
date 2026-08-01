-- ============================================================================
-- Expand normal available job discovery radius
-- ============================================================================

begin;

create or replace function public.get_ranked_available_jobs(
  p_provider_id uuid,
  p_category_id uuid,
  p_city text default null,
  p_districts text[] default null,
  p_urgent_only boolean default false,
  p_budget_min numeric default null,
  p_budget_max numeric default null,
  p_limit integer default 20,
  p_offset integer default 0
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_provider provider_profiles%rowtype;
  v_profile record;
  v_lat double precision;
  v_lng double precision;
  v_city text;
  v_radius double precision := 20.0;
  v_has_coords boolean;
  v_working_districts text[];
  v_limit integer := least(greatest(coalesce(p_limit, 20), 1), 50);
  v_offset integer := greatest(coalesce(p_offset, 0), 0);
  result jsonb;
begin
  select * into v_provider
  from public.provider_profiles
  where id = p_provider_id;

  if not found then
    raise sqlstate 'PT404' using
      message = 'Hizmet veren profili bulunamadi.',
      errcode = 'provider_not_found';
  end if;

  if v_provider.profile_id <> auth.uid() then
    raise sqlstate 'PT403' using
      message = 'Bu hizmet veren profili size ait degil.',
      errcode = 'not_provider_owner';
  end if;

  if v_provider.verification_status <> 'approved' then
    raise sqlstate 'PT403' using
      message = 'Hesabiniz henuz onaylanmadi.',
      errcode = 'provider_not_approved';
  end if;

  if v_provider.category_id <> p_category_id then
    return '[]'::jsonb;
  end if;

  select city, district, latitude, longitude
  into v_profile
  from public.profiles
  where id = v_provider.profile_id;

  v_lat := v_profile.latitude;
  v_lng := v_profile.longitude;
  v_city := coalesce(nullif(btrim(p_city), ''), v_profile.city);
  v_working_districts := case
    when p_districts is not null and array_length(p_districts, 1) > 0
    then p_districts
    when v_provider.working_districts is not null
      and array_length(v_provider.working_districts, 1) > 0
    then v_provider.working_districts
    else null
  end;
  v_has_coords := v_lat is not null
              and v_lng is not null
              and (abs(v_lat) > 0.01 or abs(v_lng) > 0.01);

  select coalesce(
    jsonb_agg(to_jsonb(r) order by r.visibility_score desc, r.created_at desc),
    '[]'::jsonb
  )
  into result
  from (
    select
      j.*,
      count(o.id) as offer_count,
      case
        when v_has_coords and j.latitude is not null and j.longitude is not null
        then public.haversine_km(v_lat, v_lng, j.latitude, j.longitude)
        else null
      end as distance_km,
      (
        35 +
        case
          when v_has_coords and j.latitude is not null and j.longitude is not null
            and public.haversine_km(v_lat, v_lng, j.latitude, j.longitude) <= 3
          then 25
          when v_has_coords and j.latitude is not null and j.longitude is not null
            and public.haversine_km(v_lat, v_lng, j.latitude, j.longitude) <= v_radius
          then 18
          when v_city is not null and j.city = v_city
          then 20 else 0
        end +
        case
          when v_working_districts is not null
            and j.district = any(v_working_districts)
          then 15
          when v_working_districts is null
            and v_profile.district is not null
            and j.district = v_profile.district
          then 10
          else 0
        end +
        case when j.is_urgent then 15 else 0 end +
        case
          when p_budget_min is null and p_budget_max is null then 5
          when j.budget_min is null and j.budget_max is null then 0
          when coalesce(j.budget_max, j.budget_min, 0) >= coalesce(p_budget_min, 0)
            and coalesce(j.budget_min, j.budget_max, 999999999) <= coalesce(p_budget_max, 999999999)
          then 15
          else 0
        end +
        greatest(0, 10 - count(o.id)::int * 2) +
        greatest(0, 10 - floor(extract(epoch from (now() - j.created_at)) / 86400.0))::int
      )::numeric(10, 3) as visibility_score
    from public.jobs j
    left join public.offers o on o.job_id = j.id
    where j.category_id = p_category_id
      and j.status in ('pending', 'offered')
      and (
        not v_has_coords
        or (
          j.latitude is not null
          and j.longitude is not null
          and public.haversine_km(v_lat, v_lng, j.latitude, j.longitude) <= v_radius
        )
        or (
          (j.latitude is null or j.longitude is null)
          and v_city is not null
          and j.city = v_city
        )
      )
      and (p_city is null or btrim(p_city) = '' or j.city = btrim(p_city))
      and (
        p_districts is null
        or array_length(p_districts, 1) is null
        or j.district = any(p_districts)
      )
      and (p_urgent_only is false or j.is_urgent = true)
      and (p_budget_min is null or j.budget_max is null or j.budget_max >= p_budget_min)
      and (p_budget_max is null or j.budget_min is null or j.budget_min <= p_budget_max)
    group by j.id
    order by visibility_score desc, j.created_at desc
    limit v_limit
    offset v_offset
  ) r;

  return result;
end;
$$;

grant execute on function public.get_ranked_available_jobs(
  uuid, uuid, text, text[], boolean, numeric, numeric, integer, integer
) to authenticated;

commit;
