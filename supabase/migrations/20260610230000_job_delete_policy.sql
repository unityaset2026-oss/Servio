create policy "Customer can delete own pending jobs"
  on public.jobs
  for delete
  using (customer_id = auth.uid() and status = 'pending');

grant delete on public.jobs to authenticated;
