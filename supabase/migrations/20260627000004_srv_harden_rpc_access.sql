-- SRV Points: Explicitly revoke execute on internal/privileged RPCs
-- PostgreSQL creates functions with PUBLIC execute by default.
-- This migration ensures only service_role (or explicit grants) can call these.

-- Internal helpers – only called by triggers or other RPCs, never by clients
revoke execute on function public.update_srv_loyalty_after_completion(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.release_srv_discount_transfer(uuid) from public, anon, authenticated;
revoke execute on function public.refund_srv_discount_transfer(uuid) from public, anon, authenticated;

-- Risk evaluation – admin-only or trigger-invoked
revoke execute on function public.evaluate_srv_transaction_risk(uuid) from public, anon, authenticated;

-- Cron/scheduled helpers – no direct client access
revoke execute on function public.expire_campaigns() from public, anon, authenticated;
revoke execute on function public.expire_provider_promotions() from public, anon, authenticated;

-- Admin-only RPCs – already guarded by internal admin check, but revoke from anon for defense-in-depth
revoke execute on function public.admin_approve_srv_transaction(uuid, text) from anon;
revoke execute on function public.admin_cancel_srv_transaction(uuid, text) from anon;
revoke execute on function public.admin_freeze_srv_wallet(uuid, text) from anon;
revoke execute on function public.admin_unfreeze_srv_wallet(uuid, text) from anon;
revoke execute on function public.admin_mark_srv_transaction_under_review(uuid, text) from anon;

-- Regrant to authenticated (gated by internal admin check in each function body)
grant execute on function public.admin_approve_srv_transaction(uuid, text) to authenticated;
grant execute on function public.admin_cancel_srv_transaction(uuid, text) to authenticated;
grant execute on function public.admin_freeze_srv_wallet(uuid, text) to authenticated;
grant execute on function public.admin_unfreeze_srv_wallet(uuid, text) to authenticated;
grant execute on function public.admin_mark_srv_transaction_under_review(uuid, text) to authenticated;

-- Duplicate discount request prevention: at most one active request per offer
create unique index idx_srv_discount_one_active_per_offer
  on public.srv_discount_requests(offer_id)
  where status in ('pending', 'accepted');
