-- Favorite providers table
create table public.favorite_providers (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  created_at timestamptz not null default now(),
  unique(customer_id, provider_id)
);

-- Indexes for common queries
create index idx_favorite_providers_customer_id
  on public.favorite_providers(customer_id);
create index idx_favorite_providers_provider_id
  on public.favorite_providers(provider_id);

-- Enable RLS
alter table public.favorite_providers enable row level security;

-- Customer can read only own favorites
create policy "Customer can read own favorites" on public.favorite_providers
  for select using (customer_id = auth.uid());

-- Customer can insert only own favorites
create policy "Customer can insert own favorites" on public.favorite_providers
  for insert with check (customer_id = auth.uid());

-- Customer can delete only own favorites
create policy "Customer can delete own favorites" on public.favorite_providers
  for delete using (customer_id = auth.uid());

-- Admin can manage all favorites
create policy "Admin can manage all favorites" on public.favorite_providers
  for all using (public.is_admin());
