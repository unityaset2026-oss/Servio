-- Grant notification table privileges to service_role for Edge Functions.
-- Service role bypasses RLS but still needs explicit GRANT on tables.

grant select, insert, update, delete on public.notifications to service_role;
grant select, insert, update, delete on public.notification_tokens to service_role;
