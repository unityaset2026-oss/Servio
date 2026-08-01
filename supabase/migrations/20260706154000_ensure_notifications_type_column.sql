-- Guard against environments where SRV notification migrations ran before
-- notifications.notification_type existed.

alter table public.notifications
  add column if not exists notification_type text;
