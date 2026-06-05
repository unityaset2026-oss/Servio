alter table public.profiles
  add column if not exists email text,
  add column if not exists address text,
  add column if not exists customer_type text
    check (customer_type in ('individual', 'corporate')),
  add column if not exists preferred_category_ids uuid[] default '{}';

alter table public.provider_profiles
  add column if not exists emergency_service boolean default false,
  add column if not exists emergency_radius_km numeric(5,2);

create table if not exists public.provider_payment_details (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid unique not null references public.profiles(id) on delete cascade,
  provider_profile_id uuid unique references public.provider_profiles(id) on delete cascade,
  account_holder_name text,
  iban text,
  identity_number text,
  tax_number text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create trigger update_provider_payment_details_updated_at
  before update on public.provider_payment_details
  for each row execute function public.update_updated_at_column();

alter table public.provider_payment_details enable row level security;

create policy "Provider can read own payment details"
  on public.provider_payment_details
  for select
  using (profile_id = auth.uid() or public.is_admin());

create policy "Provider can insert own payment details"
  on public.provider_payment_details
  for insert
  with check (profile_id = auth.uid());

create policy "Provider can update own payment details"
  on public.provider_payment_details
  for update
  using (profile_id = auth.uid())
  with check (profile_id = auth.uid());

create policy "Admin can manage provider payment details"
  on public.provider_payment_details
  for all
  using (public.is_admin())
  with check (public.is_admin());
