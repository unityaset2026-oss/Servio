drop policy if exists "Customer can insert jobs" on public.jobs;

create policy "Customer can insert jobs"
  on public.jobs
  for insert
  with check (customer_id = auth.uid());

drop function if exists public.create_job(jsonb);
