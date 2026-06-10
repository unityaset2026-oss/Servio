create table if not exists public.corporate_profiles (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid unique not null references public.profiles(id) on delete cascade,
  company_name text not null,
  tax_office text,
  tax_number text,
  sector text,
  authorized_person_name text,
  authorized_person_title text,
  address text,
  district text,
  city text,
  is_verified boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create trigger update_corporate_profiles_updated_at
  before update on public.corporate_profiles
  for each row execute function public.update_updated_at_column();

alter table public.corporate_profiles enable row level security;

create policy "Corporate owner can read own profile"
  on public.corporate_profiles
  for select
  using (profile_id = auth.uid() or public.is_admin());

create policy "Corporate owner can insert own profile"
  on public.corporate_profiles
  for insert
  with check (profile_id = auth.uid());

create policy "Corporate owner can update own profile"
  on public.corporate_profiles
  for update
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

create policy "Admin can manage corporate profiles"
  on public.corporate_profiles
  for all
  using (public.is_admin())
  with check (public.is_admin());

grant select, insert, update on public.corporate_profiles
  to authenticated;
