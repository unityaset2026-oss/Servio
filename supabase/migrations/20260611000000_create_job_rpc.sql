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
    budget_min, budget_max, preferred_date, image_urls
  )
  values (
    -- Use auth.uid() directly so it always matches the RLS expectation
    auth.uid(),
    (payload->>'category_id')::uuid,
    payload->>'title',
    nullif(payload->>'description', ''),
    (payload->>'is_urgent')::boolean,
    nullif(payload->>'city', ''),
    nullif(payload->>'district', ''),
    nullif(payload->>'address', ''),
    case when payload->>'budget_min' is not null then (payload->>'budget_min')::numeric end,
    case when payload->>'budget_max' is not null then (payload->>'budget_max')::numeric end,
    case when payload->>'preferred_date' is not null then (payload->>'preferred_date')::date end,
    coalesce((payload->'image_urls')::text[], '{}')
  )
  returning row_to_json(jobs.*) into result;

  return result;
end;
$$;

grant execute on function public.create_job(jsonb) to authenticated;
