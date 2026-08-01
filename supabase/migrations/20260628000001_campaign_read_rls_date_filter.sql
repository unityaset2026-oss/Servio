-- Update campaign public read policy to include date range filtering.
-- This migration handles environments where 20260627000001 was already applied
-- without the date-range condition (pre-20260628).

-- Drop the old policy if it exists
drop policy if exists "Anyone can read active campaigns" on public.campaigns;

-- Recreate with date range bounds
create policy "Anyone can read active campaigns"
  on public.campaigns
  for select
  using (
    status = 'active'
    and start_date <= current_date
    and end_date >= current_date
  );
