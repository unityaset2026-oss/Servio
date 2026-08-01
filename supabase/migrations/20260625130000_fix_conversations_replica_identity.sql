-- REPLICA IDENTITY FULL ensures UPDATE events carry all column data,
-- allowing Supabase Realtime to evaluate subscription filters on
-- customer_id and provider_id columns.
alter table public.conversations replica identity full;
