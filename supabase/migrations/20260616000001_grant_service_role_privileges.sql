-- Grant table privileges to service_role for admin panel server actions.
-- Service role bypasses RLS but still needs explicit GRANT on tables.

grant select, insert, update, delete on public.profiles to service_role;
grant select, insert, update, delete on public.provider_profiles to service_role;
grant select, insert, update, delete on public.provider_documents to service_role;
grant select, insert, update, delete on public.jobs to service_role;
grant select, insert, update, delete on public.transactions to service_role;
grant select, insert, update, delete on public.refund_requests to service_role;
grant select, insert, update, delete on public.offers to service_role;
grant select, insert, update, delete on public.appointments to service_role;
grant select, insert, update, delete on public.reviews to service_role;
grant select, insert, update, delete on public.categories to service_role;
grant select on public.provider_document_types to service_role;
grant select on public.media_files to service_role;
