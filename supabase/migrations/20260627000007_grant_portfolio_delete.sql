-- Grant delete privilege on portfolio_items to authenticated users.
-- RLS policies already scope deletions to the owner, but the table-level
-- GRANT was missing (only select, insert, update were granted before).
grant delete on public.portfolio_items to authenticated;
