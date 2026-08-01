-- Add emergency service fields to jobs table
alter table public.jobs
  add column if not exists emergency_radius_km numeric(5,2) default 5.00,
  add column if not exists live_location_enabled boolean default false;

-- Index for emergency job dispatch queries
create index if not exists idx_jobs_urgent_geo
  on public.jobs(is_urgent, status, city, district)
  where is_urgent = true and status = 'pending';

-- Update create_job RPC to handle new emergency fields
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
    coalesce((payload->'image_urls')::text[], '{}'),
    case when payload->>'emergency_radius_km' is not null then (payload->>'emergency_radius_km')::numeric end,
    coalesce((payload->>'live_location_enabled')::boolean, false)
  )
  returning row_to_json(jobs.*) into result;

  return result;
end;
$$;
