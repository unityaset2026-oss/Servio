alter table public.provider_profiles
  add column if not exists verification_status text not null default 'pending'
    check (
      verification_status in (
        'pending',
        'approved',
        'needs_revision',
        'rejected'
      )
    ),
  add column if not exists verification_note text,
  add column if not exists verified_at timestamptz,
  add column if not exists verified_by uuid references public.profiles(id);

update public.provider_profiles
set verification_status = case
  when is_verified then 'approved'
  else verification_status
end;

create index if not exists idx_provider_profiles_verification_status
  on public.provider_profiles(verification_status);

drop policy if exists "Anyone can read provider profiles"
  on public.provider_profiles;

create policy "Anyone can read provider profiles"
  on public.provider_profiles
  for select
  using (
    verification_status = 'approved'
    or profile_id = auth.uid()
    or public.is_admin()
  );

drop policy if exists "Providers can read relevant jobs"
  on public.jobs;

create policy "Providers can read relevant jobs"
  on public.jobs
  for select
  using (
    exists (
      select 1
      from public.provider_profiles pp
      where pp.profile_id = auth.uid()
      and pp.category_id = jobs.category_id
      and pp.verification_status = 'approved'
    )
    and status in ('pending', 'offered')
  );

drop policy if exists "Provider can insert offers"
  on public.offers;

create policy "Provider can insert offers"
  on public.offers
  for insert
  with check (
    exists (
      select 1
      from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
      and verification_status = 'approved'
    )
  );
