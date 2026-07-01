create table if not exists public.sms_delivery_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  phone text not null,
  provider text not null default 'netgsm',
  status text not null check (status in ('sent', 'failed')),
  provider_code text,
  provider_job_id text,
  error_message text,
  provider_response text,
  created_at timestamptz not null default now()
);

create index if not exists sms_delivery_events_phone_created_idx
  on public.sms_delivery_events (phone, created_at desc);

create index if not exists sms_delivery_events_user_created_idx
  on public.sms_delivery_events (user_id, created_at desc);

alter table public.sms_delivery_events enable row level security;

revoke all on public.sms_delivery_events from anon, authenticated;
