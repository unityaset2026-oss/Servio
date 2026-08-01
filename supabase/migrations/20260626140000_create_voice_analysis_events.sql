create table if not exists public.voice_analysis_events (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  transcript text,
  category_id uuid,
  category_confidence double precision,
  budget_max double precision,
  warnings jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_voice_analysis_events_profile_created
  on public.voice_analysis_events (profile_id, created_at desc);

alter table public.voice_analysis_events enable row level security;

create policy "Users can view their own voice analysis events"
  on public.voice_analysis_events
  for select
  using (auth.uid() = profile_id);
