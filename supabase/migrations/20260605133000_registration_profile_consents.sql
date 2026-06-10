alter table public.profiles
  add column if not exists is_profile_completed boolean default false;

update public.profiles
set is_profile_completed = true
where is_profile_completed = false
  and (
    city is not null
    or district is not null
    or exists (
      select 1
      from public.provider_profiles
      where provider_profiles.profile_id = profiles.id
    )
  );

create table if not exists public.legal_consents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  consent_type text not null check (
    consent_type in ('kvkk', 'user_agreement', 'marketing')
  ),
  accepted boolean not null default false,
  document_version text not null default '1.0',
  accepted_at timestamptz default now(),
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(user_id, consent_type)
);

create trigger update_legal_consents_updated_at
  before update on public.legal_consents
  for each row execute function public.update_updated_at_column();

alter table public.legal_consents enable row level security;

create policy "Users can read own legal consents"
  on public.legal_consents
  for select
  using (user_id = auth.uid() or public.is_admin());

create policy "Users can insert own legal consents"
  on public.legal_consents
  for insert
  with check (user_id = auth.uid());

create policy "Users can update own legal consents"
  on public.legal_consents
  for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "Admin can manage legal consents"
  on public.legal_consents
  for all
  using (public.is_admin())
  with check (public.is_admin());
