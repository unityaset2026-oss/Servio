-- ═══════════════════════════════════════════════
-- Performance indexes for frequently filtered columns
-- ═══════════════════════════════════════════════

-- eq() filter columns without existing indexes
create index if not exists idx_portfolio_items_provider_id
  on public.portfolio_items(provider_id);
create index if not exists idx_transactions_provider_id
  on public.transactions(provider_id);
create index if not exists idx_payout_requests_provider_id
  on public.payout_requests(provider_id);
create index if not exists idx_refund_requests_requested_by
  on public.refund_requests(requested_by);
create index if not exists idx_provider_profiles_is_verified
  on public.provider_profiles(is_verified);
create index if not exists idx_categories_name
  on public.categories(name);
create index if not exists idx_categories_is_active
  on public.categories(is_active);
create index if not exists idx_cities_is_active
  on public.cities(is_active);
create index if not exists idx_service_regions_is_active
  on public.service_regions(is_active);
create index if not exists idx_provider_document_types_is_active
  on public.provider_document_types(is_active);
create index if not exists idx_jobs_city
  on public.jobs(city);

-- Foreign key columns without explicit indexes (join + cascade perf)
create index if not exists idx_appointments_job_id
  on public.appointments(job_id);
create index if not exists idx_appointments_offer_id
  on public.appointments(offer_id);
create index if not exists idx_conversations_job_id
  on public.conversations(job_id);
create index if not exists idx_messages_sender_id
  on public.messages(sender_id);
create index if not exists idx_reviews_job_id
  on public.reviews(job_id);
create index if not exists idx_reviews_reviewer_id
  on public.reviews(reviewer_id);
create index if not exists idx_transactions_offer_id
  on public.transactions(offer_id);
create index if not exists idx_payout_requests_transaction_id
  on public.payout_requests(transaction_id);
create index if not exists idx_refund_requests_transaction_id
  on public.refund_requests(transaction_id);
create index if not exists idx_refund_requests_job_id
  on public.refund_requests(job_id);
create index if not exists idx_provider_documents_document_type_id
  on public.provider_documents(document_type_id);
create index if not exists idx_provider_documents_reviewed_by
  on public.provider_documents(reviewed_by);
