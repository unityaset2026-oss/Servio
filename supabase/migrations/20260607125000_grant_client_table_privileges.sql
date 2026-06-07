grant usage on schema public to anon, authenticated;

grant select on public.categories
  to anon, authenticated;

grant select on public.cities,
  public.districts,
  public.service_regions,
  public.provider_document_types
  to anon, authenticated;

grant select, insert, update on public.profiles
  to authenticated;

grant select, insert, update on public.provider_profiles
  to authenticated;

grant select, insert, update on public.provider_documents
  to authenticated;

grant select, insert, update on public.provider_payment_details
  to authenticated;

grant select, insert, update on public.legal_consents
  to authenticated;
