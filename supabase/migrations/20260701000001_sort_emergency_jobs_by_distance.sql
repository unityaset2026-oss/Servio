-- Keep emergency job ordering distance-first. Paid promotion must not affect
-- emergency/roadside assistance ranking ahead of proximity and eligibility.

begin;

create or replace function public.get_nearby_emergency_jobs(
  p_provider_id uuid,
  p_category_id uuid,
  p_limit integer default 20
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_provider provider_profiles%rowtype;
  v_lat double precision;
  v_lng double precision;
  v_city text;
  v_radius double precision;
  v_has_coords boolean;
  v_limit integer;
  result jsonb;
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

  if v_provider.verification_status <> 'approved' then
    raise sqlstate 'PT403' using
      message = 'Hesabiniz henuz onaylanmadi.',
      errcode = 'provider_not_approved';
  end if;

  if v_provider.emergency_service is not true then
    raise sqlstate 'PT403' using
      message = 'Acil servis cagrilari icin kaydiniz bulunmuyor.',
      errcode = 'provider_not_eligible_for_emergency';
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

  v_radius := coalesce(v_provider.emergency_radius_km, 5.0);
  v_has_coords := v_lat is not null
              and v_lng is not null
              and (abs(v_lat) > 0.01 or abs(v_lng) > 0.01);
  v_limit := least(greatest(coalesce(p_limit, 20), 1), 50);

  if not v_has_coords and (v_city is null or btrim(v_city) = '') then
    raise sqlstate 'PT400' using
      message = 'Acil cagrilari listelemek icin profil konumunuzu ekleyin.',
      errcode = 'provider_location_required';
  end if;

  if v_has_coords then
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
              v_lat, v_lng,
              jobs.latitude, jobs.longitude
            ) <= v_radius
        and (v_city is null or jobs.city = v_city)
      order by public.haversine_km(
                 v_lat, v_lng,
                 jobs.latitude, jobs.longitude
               ) asc,
               jobs.created_at desc
      limit v_limit
    ) j;
  else
    select jsonb_agg(j.j)
    into result
    from (
      select to_jsonb(jobs.*) as j
      from public.jobs
      where jobs.is_urgent = true
        and jobs.category_id = p_category_id
        and jobs.status = 'pending'
        and (v_city is null or jobs.city = v_city)
      order by jobs.created_at desc
      limit v_limit
    ) j;
  end if;

  return coalesce(result, '[]'::jsonb);
end;
$$;

grant execute on function public.get_nearby_emergency_jobs(uuid, uuid, integer)
  to authenticated;

commit;
