-- Portfolio collections: groups multiple images under a title.
-- Replaces the flat portfolio_items model with a two-level hierarchy.
-- Each collection has a mandatory title and optional description.
-- Images are stored in portfolio_items with a collection_id FK.

create table public.portfolio_collections (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id) on delete cascade,
  title text not null,
  description text,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

create index idx_portfolio_collections_provider_id
  on public.portfolio_collections(provider_id);

-- Link existing portfolio_items to the new collections table.
alter table public.portfolio_items
  add column if not exists collection_id uuid
  references public.portfolio_collections(id) on delete cascade;

-- Grant CRUD on the new table.
grant select, insert, update, delete on public.portfolio_collections to authenticated;

-- RLS: public read, owner-only write.
alter table public.portfolio_collections enable row level security;

create policy "Anyone can read portfolio collections" on public.portfolio_collections
  for select using (true);

create policy "Provider can insert own collections" on public.portfolio_collections
  for insert with check (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id and profile_id = auth.uid()
    )
  );

create policy "Provider can update own collections" on public.portfolio_collections
  for update using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id and profile_id = auth.uid()
    )
  );

create policy "Provider can delete own collections" on public.portfolio_collections
  for delete using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id and profile_id = auth.uid()
    )
  );
