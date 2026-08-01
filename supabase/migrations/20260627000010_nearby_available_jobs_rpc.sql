-- Distance-based RPC for the "Yakındaki Talepler" (Nearby Requests) section
-- on the provider home screen.
--
-- Reads provider location from profiles, matches pending/offered jobs in the
-- same category within 5 km. Falls back to city-only matching when coordinates
-- are unavailable.
--
-- Sorting: within 3 km first, then 3-5 km, both by distance ascending,
-- then created_at descending as tie-breaker.

begin;

create function public.get_nearby_available_jobs(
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
  -- ── Authorisation ─────────────────────────────────────────────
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

  -- ── Location from profiles ────────────────────────────────────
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

  -- ── Query ─────────────────────────────────────────────────────
  if v_has_coords then
    select jsonb_agg(j.j)
    into result
    from (
      select
        to_jsonb(jobs.*) as j,
        public.haversine_km(v_lat, v_lng, jobs.latitude, jobs.longitude) as dist
      from public.jobs
      where jobs.category_id = p_category_id
        and jobs.status in ('pending', 'offered')
        and jobs.latitude is not null
        and jobs.longitude is not null
        and public.haversine_km(
              v_lat, v_lng,
              jobs.latitude, jobs.longitude
            ) <= v_radius
        and (v_city is null or jobs.city = v_city)
      order by
        case when public.haversine_km(v_lat, v_lng, jobs.latitude, jobs.longitude) <= 3
             then 0 else 1 end,
        dist asc,
        jobs.created_at desc
      limit v_limit
    ) j;
  else
    -- No coordinates — city-only fallback.
    if v_city is null or btrim(v_city) = '' then
      -- Without city, return the latest jobs in the category regardless.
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
