-- Create live_locations table for real-time location sharing in emergency service flow
create table if not exists public.live_locations (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  latitude double precision not null,
  longitude double precision not null,
  heading double precision,
  speed double precision,
  accuracy double precision,
  expires_at timestamptz not null,
  created_at timestamptz default now()
);

-- Indexes for common query patterns
create index if not exists idx_live_locations_job_id
  on public.live_locations(job_id, created_at desc);
create index if not exists idx_live_locations_expires_at
  on public.live_locations(expires_at);
create index if not exists idx_live_locations_profile_id
  on public.live_locations(profile_id);

-- Enable RLS
alter table public.live_locations enable row level security;

-- Participants of the job can read live locations
create policy "Job participants can read live locations"
  on public.live_locations
  for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.jobs
      where jobs.id = live_locations.job_id
      and jobs.customer_id = auth.uid()
    )
    or exists (
      select 1 from public.offers
      where offers.job_id = live_locations.job_id
      and offers.provider_id = auth.uid()
      and offers.status = 'accepted'
    )
  );

-- Only job participants can insert their own location
create policy "Job participants can insert own location"
  on public.live_locations
  for insert
  with check (
    profile_id = auth.uid()
    and (
      exists (
        select 1 from public.jobs
        where jobs.id = live_locations.job_id
        and jobs.customer_id = auth.uid()
      )
      or exists (
        select 1 from public.offers
        where offers.job_id = live_locations.job_id
        and offers.provider_id = auth.uid()
        and offers.status = 'accepted'
      )
    )
  );

-- Users can update their own location records
create policy "Users can update own location records"
  on public.live_locations
  for update
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

-- Users can delete their own location records
create policy "Users can delete own location records"
  on public.live_locations
  for delete
  using (profile_id = auth.uid());

-- Admin can manage all
create policy "Admin can manage all live locations"
  on public.live_locations
  for all
  using (public.is_admin())
  with check (public.is_admin());

-- Grant privileges to authenticated users
grant select, insert, update, delete on public.live_locations to authenticated;
