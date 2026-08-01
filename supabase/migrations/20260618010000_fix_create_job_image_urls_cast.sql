-- Fix: jsonb cannot be cast directly to text[].
-- Use jsonb_array_elements_text for safe conversion.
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
    emergency_radius_km, live_location_enabled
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
    coalesce((payload->>'live_location_enabled')::boolean, false)
  )
  returning row_to_json(jobs.*) into result;

  return result;
end;
$$;

grant execute on function public.create_job(jsonb) to authenticated;
