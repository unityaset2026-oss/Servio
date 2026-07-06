-- ============================================================================
-- Add notification routing columns used by SRV notification triggers
-- ============================================================================

begin;

alter table public.notifications
  add column if not exists route text,
  add column if not exists route_params jsonb;

commit;
