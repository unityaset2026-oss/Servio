-- SRV Points RLS Policies
-- All balance-changing operations go through RPC/Edge Functions, not direct client inserts/updates
-- service_role bypasses RLS by default in Supabase; no explicit policies needed.

-- ============================================================================
-- Enable RLS on all SRV tables
-- ============================================================================

alter table public.srv_points_wallets enable row level security;
alter table public.srv_points_transactions enable row level security;
alter table public.srv_discount_requests enable row level security;
alter table public.srv_loyalty_rewards enable row level security;
alter table public.campaigns enable row level security;
alter table public.provider_promotions enable row level security;

-- ============================================================================
-- srv_points_wallets policies
-- ============================================================================

create policy "Users can read own customer wallet"
  on public.srv_points_wallets
  for select
  using (
    profile_id = auth.uid() and role = 'customer'
  );

create policy "Provider owners can read own provider wallet"
  on public.srv_points_wallets
  for select
  using (
    role = 'provider'
    and exists (
      select 1 from public.provider_profiles pp
      where pp.id = srv_points_wallets.provider_id
        and pp.profile_id = auth.uid()
    )
  );

create policy "Admin can read all wallets"
  on public.srv_points_wallets
  for select
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

-- ============================================================================
-- srv_points_transactions policies
-- ============================================================================

create policy "Users can read own transactions"
  on public.srv_points_transactions
  for select
  using (
    from_profile_id = auth.uid() or to_profile_id = auth.uid()
    or exists (
      select 1 from public.provider_profiles pp
      where (pp.id = from_provider_id or pp.id = to_provider_id)
        and pp.profile_id = auth.uid()
    )
  );

create policy "Admin can read all transactions"
  on public.srv_points_transactions
  for select
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

create policy "Admin can update transaction status"
  on public.srv_points_transactions
  for update
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  )
  with check (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

-- ============================================================================
-- srv_discount_requests policies
-- ============================================================================

create policy "Customer can read own discount requests"
  on public.srv_discount_requests
  for select
  using (
    customer_id = auth.uid()
  );

create policy "Provider can read incoming discount requests"
  on public.srv_discount_requests
  for select
  using (
    exists (
      select 1 from public.provider_profiles pp
      where pp.id = srv_discount_requests.provider_id
        and pp.profile_id = auth.uid()
    )
  );

create policy "Admin can read all discount requests"
  on public.srv_discount_requests
  for select
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

-- ============================================================================
-- srv_loyalty_rewards policies
-- ============================================================================

create policy "Customer can read own loyalty rewards"
  on public.srv_loyalty_rewards
  for select
  using (
    customer_id = auth.uid()
  );

create policy "Provider can read own loyalty rewards"
  on public.srv_loyalty_rewards
  for select
  using (
    exists (
      select 1 from public.provider_profiles pp
      where pp.id = srv_loyalty_rewards.provider_id
        and pp.profile_id = auth.uid()
    )
  );

create policy "Admin can read all loyalty rewards"
  on public.srv_loyalty_rewards
  for select
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

-- ============================================================================
-- campaigns policies
-- ============================================================================

create policy "Anyone can read active campaigns"
  on public.campaigns
  for select
  using (
    status = 'active'
    and start_date <= current_date
    and end_date >= current_date
  );

create policy "Provider can read own campaigns"
  on public.campaigns
  for select
  using (
    exists (
      select 1 from public.provider_profiles pp
      where pp.id = campaigns.provider_id
        and pp.profile_id = auth.uid()
    )
  );

-- Provider INSERT and UPDATE removed (see 20260627000005 migration)
-- All campaign mutations go through RPCs with server-side checks.

create policy "Admin can read all campaigns"
  on public.campaigns
  for select
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

create policy "Admin can update any campaign"
  on public.campaigns
  for update
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  )
  with check (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

-- ============================================================================
-- provider_promotions policies
-- ============================================================================

create policy "Provider can read own promotions"
  on public.provider_promotions
  for select
  using (
    exists (
      select 1 from public.provider_profiles pp
      where pp.id = provider_promotions.provider_id
        and pp.profile_id = auth.uid()
    )
  );

create policy "Admin can read all promotions"
  on public.provider_promotions
  for select
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

create policy "Admin can update promotions"
  on public.provider_promotions
  for update
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  )
  with check (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

-- ============================================================================
-- Grant table privileges to authenticated users
-- ============================================================================

grant select on public.srv_points_wallets to authenticated;
grant select on public.srv_points_transactions to authenticated;
grant select on public.srv_discount_requests to authenticated;
grant select on public.srv_loyalty_rewards to authenticated;
grant select on public.campaigns to authenticated;
grant select on public.provider_promotions to authenticated;

-- Grant execute on user-facing RPCs (all have built-in auth checks)
grant execute on function public.confirm_service_completion(uuid, uuid, text) to authenticated;
grant execute on function public.request_srv_discount(uuid, int) to authenticated;
grant execute on function public.respond_srv_discount_request(uuid, boolean) to authenticated;
grant execute on function public.purchase_provider_promotion(text, uuid, int) to authenticated;
grant execute on function public.create_campaign(text, text, numeric, uuid, text, text[], text, text, date, date) to authenticated;
grant execute on function public.boost_campaign_with_srv(uuid, int) to authenticated;

-- Admin-only RPCs (gated by internal admin check)
grant execute on function public.admin_approve_srv_transaction(uuid, text) to authenticated;
grant execute on function public.admin_cancel_srv_transaction(uuid, text) to authenticated;
grant execute on function public.admin_freeze_srv_wallet(uuid, text) to authenticated;
grant execute on function public.admin_unfreeze_srv_wallet(uuid, text) to authenticated;
grant execute on function public.admin_mark_srv_transaction_under_review(uuid, text) to authenticated;
