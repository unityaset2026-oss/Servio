-- Allow get_nearby_emergency_jobs to fall back to city-only matching
-- when the provider has no meaningful coordinates (lat/lng near 0).
create or replace function public.get_nearby_emergency_jobs(
  p_category_id   uuid,
  p_latitude      double precision,
  p_longitude     double precision,
  p_max_radius_km double precision default 10.0,
  p_city          text default null,
  p_limit         integer default 20
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  has_coords boolean;
  result jsonb;
begin
  -- Consider coordinates meaningful only if significantly away from (0,0).
  has_coords := abs(p_latitude) > 0.01 or abs(p_longitude) > 0.01;

  if has_coords then
    select jsonb_agg(j.j)
    into result
    from (
      select to_jsonb(jobs.*) as j
      from public.jobs
      where jobs.is_urgent = true
        and jobs.category_id = p_category_id
        and jobs.status = 'pending'
        and jobs.latitude is not null
        and jobs.longitude is not null
        and public.haversine_km(
              p_latitude, p_longitude,
              jobs.latitude, jobs.longitude
            ) <= p_max_radius_km
        and (p_city is null or jobs.city = p_city)
      order by jobs.created_at desc
      limit p_limit
    ) j;
  else
    -- No provider coordinates — city-only matching.
    select jsonb_agg(j.j)
    into result
    from (
      select to_jsonb(jobs.*) as j
      from public.jobs
      where jobs.is_urgent = true
        and jobs.category_id = p_category_id
        and jobs.status = 'pending'
        and (p_city is null or jobs.city = p_city)
      order by jobs.created_at desc
      limit p_limit
    ) j;
  end if;

  return coalesce(result, '[]'::jsonb);
end;
$$;

grant execute on function public.get_nearby_emergency_jobs(
  uuid, double precision, double precision, double precision, text, integer
) to authenticated;
