-- Drop existing check constraint
alter table public.media_files
  drop constraint if exists media_files_entity_type_check;

-- Add updated check constraint including provider_document
alter table public.media_files
  add constraint media_files_entity_type_check
  check (entity_type in ('avatar', 'job', 'portfolio', 'chat', 'review', 'provider_document'));
