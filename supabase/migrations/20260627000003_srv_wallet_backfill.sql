-- SRV Points: Backfill wallets for all existing profiles and provider_profiles
-- Trigger only fires on INSERT, this covers all pre-existing records

do $$
begin
  -- Backfill customer wallets for existing profiles that have no wallet yet
  insert into public.srv_points_wallets(profile_id, role)
  select p.id, 'customer'
  from public.profiles p
  where not exists (
    select 1 from public.srv_points_wallets w
    where w.profile_id = p.id and w.role = 'customer'
  );

  -- Backfill provider wallets for existing provider_profiles that have no wallet yet
  insert into public.srv_points_wallets(profile_id, provider_id, role)
  select pp.profile_id, pp.id, 'provider'
  from public.provider_profiles pp
  where not exists (
    select 1 from public.srv_points_wallets w
    where w.provider_id = pp.id and w.role = 'provider'
  );
end
$$;
