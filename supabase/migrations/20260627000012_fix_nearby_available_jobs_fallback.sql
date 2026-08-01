-- Fix get_nearby_available_jobs: when the provider has coordinates, also
-- include city-matched jobs that lack coordinates (city-only fallback).
-- Previously the coords branch required jobs.latitude/longitude IS NOT NULL
-- which silently dropped jobs without location data even in the same city.
--
-- Sort order: within 3 km → 3-5 km → no-coords city match → created_at desc.

begin;

create or replace function public.get_nearby_available_jobs(
  p_provider_id uuid,
  p_category_id uuid,
  p_limit       integer default 20
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_provider   provider_profiles%rowtype;
  v_lat        double precision;
  v_lng        double precision;
  v_city       text;
  v_radius     double precision := 5.0;
  v_has_coords boolean;
  v_limit      integer;
  result       jsonb;
begin
  select * into v_provider
  from provider_profiles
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

  if v_provider.category_id <> p_category_id then
    raise sqlstate 'PT403' using
      message = 'Bu kategoride hizmet veremezsiniz.',
      errcode = 'category_mismatch';
  end if;

  select pr.latitude,
         pr.longitude,
         pr.city
  into v_lat, v_lng, v_city
  from profiles pr
  where pr.id = v_provider.profile_id;

  v_has_coords := v_lat is not null
              and v_lng is not null
              and (abs(v_lat) > 0.01 or abs(v_lng) > 0.01);

  v_limit := least(greatest(coalesce(p_limit, 20), 1), 50);

  if v_has_coords then
    select jsonb_agg(j.j)
    into result
    from (
      select
        to_jsonb(jobs.*) as j,
        case
          when jobs.latitude is not null and jobs.longitude is not null
          then public.haversine_km(v_lat, v_lng, jobs.latitude, jobs.longitude)
          else null
        end as dist
      from public.jobs
      where jobs.category_id = p_category_id
        and jobs.status in ('pending', 'offered')
        and (
          (
            jobs.latitude is not null
            and jobs.longitude is not null
            and public.haversine_km(
                  v_lat, v_lng,
                  jobs.latitude, jobs.longitude
                ) <= v_radius
          )
          or
          (
            (jobs.latitude is null or jobs.longitude is null)
            and v_city is not null
            and jobs.city = v_city
          )
        )
      order by
        case
          when jobs.latitude is null or jobs.longitude is null then 2
          when public.haversine_km(v_lat, v_lng, jobs.latitude, jobs.longitude) <= 3 then 0
          else 1
        end,
        dist asc nulls last,
        jobs.created_at desc
      limit v_limit
    ) j;
  else
    if v_city is null or btrim(v_city) = '' then
      select jsonb_agg(j.j)
      into result
      from (
        select to_jsonb(jobs.*) as j
        from public.jobs
        where jobs.category_id = p_category_id
          and jobs.status in ('pending', 'offered')
        order by jobs.created_at desc
        limit v_limit
      ) j;
    else
      select jsonb_agg(j.j)
      into result
      from (
        select to_jsonb(jobs.*) as j
        from public.jobs
        where jobs.category_id = p_category_id
          and jobs.status in ('pending', 'offered')
          and jobs.city = v_city
        order by jobs.created_at desc
        limit v_limit
      ) j;
    end if;
  end if;

  return coalesce(result, '[]'::jsonb);
end;
$$;

grant execute on function public.get_nearby_available_jobs(
  uuid, uuid, integer
) to authenticated;

commit;
