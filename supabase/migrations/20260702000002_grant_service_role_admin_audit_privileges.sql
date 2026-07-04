-- Grant admin audit table privileges to service_role for admin panel reads.

grant select, insert, update, delete on public.admin_audit_logs to service_role;
