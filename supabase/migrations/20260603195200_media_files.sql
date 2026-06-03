create table public.media_files (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  entity_type text not null check (entity_type in ('avatar', 'job', 'portfolio', 'chat', 'review')),
  entity_id uuid not null,
  object_key text unique not null,
  url text not null,
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0),
  width int,
  height int,
  duration_seconds int,
  created_at timestamptz default now()
);

create index idx_media_files_owner_id on public.media_files(owner_id);
create index idx_media_files_entity on public.media_files(entity_type, entity_id);
create index idx_media_files_created_at on public.media_files(created_at desc);
