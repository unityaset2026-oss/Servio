-- Grant SRV admin panel table privileges to service_role.
-- These tables were created after the initial admin service_role grants.

grant select, insert, update, delete on public.srv_points_wallets to service_role;
grant select, insert, update, delete on public.srv_points_transactions to service_role;
grant select, insert, update, delete on public.srv_discount_requests to service_role;
grant select, insert, update, delete on public.srv_loyalty_rewards to service_role;
grant select, insert, update, delete on public.srv_loyalty_usages to service_role;
grant select, insert, update, delete on public.campaigns to service_role;
grant select, insert, update, delete on public.provider_promotions to service_role;
