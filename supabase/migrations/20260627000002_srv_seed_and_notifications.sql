-- SRV Points: Seed Data & Notification Triggers

-- ============================================================================
-- NOTIFICATION TRIGGERS FOR SRV TRANSACTIONS
-- ============================================================================

-- Trigger: Insert in-app notification when an SRV transaction is created
create or replace function public.notify_srv_transaction_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile_id uuid;
  v_title text;
  v_body text;
  v_data jsonb;
begin
  -- Determine who to notify based on transaction type
  case new.transaction_type
    when 'service_reward' then
      if new.to_profile_id is not null then
        v_profile_id := new.to_profile_id;
        v_title := 'SRV Puan Kazandiniz';
        v_body := format('Hizmet dogrulamasi icin %s SRV Puan kazandiniz.', new.points_amount);
        v_data := jsonb_build_object('type', 'srv_service_reward_earned', 'job_id', new.job_id);
      end if;

    when 'provider_satisfaction_bonus' then
      if new.to_provider_id is not null then
        select pp.profile_id into v_profile_id
        from public.provider_profiles pp where pp.id = new.to_provider_id;
        v_title := 'Memnuniyet Bonusu';
        v_body := format('Musteri memnuniyeti icin %s SRV Puan bonus kazandiniz.', new.points_amount);
        v_data := jsonb_build_object('type', 'srv_provider_bonus_applied', 'job_id', new.job_id);
      end if;

    when 'provider_dissatisfaction_penalty' then
      if new.from_provider_id is not null then
        select pp.profile_id into v_profile_id
        from public.provider_profiles pp where pp.id = new.from_provider_id;
        v_title := 'Memnuniyetsizlik Cezasi';
        v_body := format('Musteri memnuniyetsizligi nedeniyle %s SRV Puan kesinti uygulandi.', new.points_amount);
        v_data := jsonb_build_object('type', 'srv_provider_penalty_applied', 'job_id', new.job_id);
      end if;

    when 'discount_transfer_hold' then
      if new.from_profile_id is not null then
        -- Notify provider about incoming discount request
        select pp.profile_id into v_profile_id
        from public.srv_discount_requests dr
        join public.provider_profiles pp on pp.id = dr.provider_id
        where dr.hold_transaction_id = new.id
        limit 1;
        if v_profile_id is not null then
          v_title := 'Yeni Indirim Talebi';
          v_body := format('Bir musteri %s SRV ile indirim talebinde bulundu.', new.points_amount);
          v_data := jsonb_build_object('type', 'srv_discount_requested', 'offer_id', new.offer_id);
        end if;
      end if;

    when 'discount_transfer_release' then
      if new.to_provider_id is not null then
        select pp.profile_id into v_profile_id
        from public.provider_profiles pp where pp.id = new.to_provider_id;
        v_title := 'SRV Indirim Aktarildi';
        v_body := format('Musteriden %s SRV Puan aktarimi gerceklesti.', new.points_amount);
        v_data := jsonb_build_object('type', 'srv_discount_released', 'job_id', new.job_id);
      end if;

    when 'discount_transfer_refund' then
      if new.from_profile_id is not null then
        v_profile_id := new.from_profile_id;
        v_title := 'SRV Puan Iade Edildi';
        v_body := format('%s SRV Puaniniz iade edildi.', new.points_amount);
        v_data := jsonb_build_object('type', 'srv_discount_refunded', 'job_id', new.job_id);
      end if;

    when 'campaign_boost', 'ad_spend' then
      if new.from_provider_id is not null then
        select pp.profile_id into v_profile_id
        from public.provider_profiles pp where pp.id = new.from_provider_id;
        v_title := 'Reklam Harcamasi';
        v_body := format('%s SRV Puan reklam/one cikarma icin harcandi.', new.points_amount);
        v_data := jsonb_build_object('type', 'srv_promotion_started');
      end if;

    else
      -- Unknown type, no notification
      return new;
  end case;

  if v_profile_id is not null then
    insert into public.notifications(profile_id, title, body, data)
    values (v_profile_id, v_title, v_body, v_data);
  end if;

  return new;
end;
$$;

create trigger on_srv_transaction_created_notify
  after insert on public.srv_points_transactions
  for each row
  execute function public.notify_srv_transaction_created();

-- ============================================================================
-- SEED DATA
-- ============================================================================

-- Seed test wallets (only if profiles exist)
do $$
declare
  v_cust_profile_id uuid;
  v_prov_profile_id uuid;
  v_prov_id uuid;
begin
  -- Try to find existing customer and provider profiles
  select id into v_cust_profile_id from public.profiles where role = 'customer' limit 1;
  select pp.id, pp.profile_id into v_prov_id, v_prov_profile_id
  from public.provider_profiles pp limit 1;

  -- Seed customer wallet with 80 SRV
  if v_cust_profile_id is not null then
    if not exists (select 1 from public.srv_points_wallets where profile_id = v_cust_profile_id and role = 'customer') then
      insert into public.srv_points_wallets(profile_id, role, total_points, available_points)
      values (v_cust_profile_id, 'customer', 80, 80);
    end if;
  end if;

  -- Seed provider wallet with 135 SRV
  if v_prov_id is not null then
    if not exists (select 1 from public.srv_points_wallets where provider_id = v_prov_id and role = 'provider') then
      insert into public.srv_points_wallets(profile_id, provider_id, role, total_points, available_points)
      values (v_prov_profile_id, v_prov_id, 'provider', 135, 135);
    end if;
  end if;

  -- Seed a test campaign (MVP: easy test)
  if v_prov_id is not null and not exists (select 1 from public.campaigns limit 1) then
    insert into public.campaigns(
      provider_id, title, description, discount_rate, category_id,
      city, districts, start_date, end_date, status
    ) values (
      v_prov_id, 'Ilk Is %10 Indirim', 'Ilk kez hizmet alacak musterilere ozel kampanya.',
      10.00, null, 'Istanbul', ARRAY['Kadikoy', 'Besiktas'],
      current_date, current_date + interval '30 days', 'active'
    );
  end if;

  -- Seed loyalty reward example (4/5 progress)
  if v_cust_profile_id is not null and v_prov_id is not null then
    if not exists (select 1 from public.srv_loyalty_rewards where customer_id = v_cust_profile_id and provider_id = v_prov_id) then
      insert into public.srv_loyalty_rewards(customer_id, provider_id, completed_count, reward_available)
      values (v_cust_profile_id, v_prov_id, 4, false);
    end if;
  end if;
end
$$;
