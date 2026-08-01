-- ============================================================================
-- SRV Notification Trigger Completeness
-- Ensures all SRV events produce notifications
-- ============================================================================

create or replace function public.on_srv_transaction_created_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_customer_id uuid;
  v_provider_id uuid;
  v_job_id uuid;
  v_notification_type text;
  v_title text;
  v_body text;
  v_route text;
  v_route_params jsonb;
begin
  -- Determine customer and provider IDs from transaction
  if new.from_profile_id is not null then
    v_customer_id := new.from_profile_id;
  elsif new.to_profile_id is not null then
    v_customer_id := new.to_profile_id;
  end if;

  if new.from_provider_id is not null then
    v_provider_id := new.from_provider_id;
  elsif new.to_provider_id is not null then
    v_provider_id := new.to_provider_id;
  end if;

  v_job_id := new.job_id;

  -- Map transaction type to notification
  case new.transaction_type
    when 'service_reward' then
      v_notification_type := 'srv_service_reward_earned';
      v_title := 'SRV Puan Kazandiniz';
      v_body := '+10 SRV hizmet tamamlama odulu kazandiniz.';
      v_route := '/srv/wallet';

    when 'provider_satisfaction_bonus' then
      v_notification_type := 'srv_provider_bonus_applied';
      v_title := 'Memnuniyet Bonusu';
      v_body := '+5 SRV musteri memnuniyet bonusu kazandiniz.';
      v_route := '/srv/wallet';

    when 'provider_dissatisfaction_penalty' then
      v_notification_type := 'srv_provider_penalty_applied';
      v_title := 'Memnuniyetsizlik Kesintisi';
      v_body := 'Dusuk memnuniyet nedeniyle -5 SRV kesinti uygulandi.';
      v_route := '/srv/wallet';

    when 'discount_transfer_hold' then
      v_notification_type := 'srv_discount_requested';
      v_title := 'Indirim Talebi Geldi';
      v_body := 'Musteri 40 SRV ile %10 indirim talep etti.';
      v_route := '/provider/srv-discount-requests';

    when 'discount_transfer_release' then
      v_notification_type := 'srv_discount_released';
      v_title := 'SRV Transferi Aktarildi';
      v_body := '40 SRV indirim transferi cuzdaniniza aktarildi.';
      v_route := '/srv/wallet';

    when 'discount_transfer_refund' then
      v_notification_type := 'srv_discount_refunded';
      v_title := 'SRV Iade Edildi';
      v_body := '40 SRV indirim talebiniz iade edildi.';
      v_route := '/srv/wallet';

    when 'ad_spend' then
      v_notification_type := 'srv_promotion_started';
      v_title := 'Profiliniz One Cikarildi';
      v_body := 'Profiliniz SRV ile one cikarildi.';
      v_route := '/provider/promotions';

    when 'campaign_boost' then
      v_notification_type := 'srv_campaign_boosted';
      v_title := 'Kampanya One Cikarildi';
      v_body := 'Kampanyaniz SRV ile one cikarildi.';
      v_route := '/provider/campaigns';

    when 'admin_adjustment' then
      v_notification_type := 'srv_transaction_under_review';
      v_title := 'SRV Islem Guncellemesi';
      v_body := coalesce(new.admin_note, 'Admin tarafindan SRV guncellemesi yapildi.');
      v_route := '/srv/transactions';

    else
      return new;
  end case;

  -- Insert notification for customer if applicable
  if v_customer_id is not null then
    insert into public.notifications(
      profile_id, notification_type, title, body,
      route, route_params, is_read, created_at
    ) values (
      v_customer_id, v_notification_type, v_title, v_body,
      v_route, jsonb_build_object('transaction_id', new.id), false, now()
    );
  end if;

  -- Insert notification for provider if applicable
  if v_provider_id is not null then
    -- Resolve profile_id from provider_profiles
    declare
      v_provider_profile_id uuid;
    begin
      select profile_id into v_provider_profile_id
      from public.provider_profiles
      where id = v_provider_id;

      if v_provider_profile_id is not null then
        case new.transaction_type
          when 'discount_transfer_hold' then
            -- Notification for provider about incoming discount request
            v_notification_type := 'srv_discount_requested';
            v_title := 'Indirim Talebi Geldi';
            v_body := 'Musteri 40 SRV ile %10 indirim talep etti.';
            v_route := '/provider/srv-discount-requests';
          when 'discount_transfer_release' then
            v_notification_type := 'srv_discount_released';
            v_title := 'SRV Transferi Geldi';
            v_body := '40 SRV indirim transferi cuzdaniniza aktarildi.';
            v_route := '/srv/wallet';
          else
            -- Use the same notification type
            null;
        end case;

        insert into public.notifications(
          profile_id, notification_type, title, body,
          route, route_params, is_read, created_at
        ) values (
          v_provider_profile_id, v_notification_type, v_title, v_body,
          v_route, jsonb_build_object('transaction_id', new.id), false, now()
        );
      end if;
    end;
  end if;

  return new;
end;
$$;

-- Ensure trigger exists (drop and recreate to avoid duplicates)
drop trigger if exists on_srv_transaction_created_notify on public.srv_points_transactions;

create trigger on_srv_transaction_created_notify
  after insert on public.srv_points_transactions
  for each row
  execute function public.on_srv_transaction_created_notify();

-- ============================================================================
-- Notification triggers for discount request responses
-- ============================================================================

create or replace function public.on_srv_discount_response_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_notification_type text;
  v_title text;
  v_body text;
begin
  if new.status = old.status then
    return new;
  end if;

  if new.status = 'accepted' then
    v_notification_type := 'srv_discount_accepted';
    v_title := 'Indirim Talebi Kabul Edildi';
    v_body := 'Hizmet veren %10 indirim talebinizi kabul etti. Hizmet tamamlaninca SRV aktarilacak.';
  elsif new.status = 'rejected' then
    v_notification_type := 'srv_discount_rejected';
    v_title := 'Indirim Talebi Reddedildi';
    v_body := 'Hizmet veren indirim talebinizi reddetti. 40 SRV bakiyenize iade edildi.';
  elsif new.status = 'released' then
    v_notification_type := 'srv_discount_released';
    v_title := 'SRV Transferi Tamamlandi';
    v_body := '40 SRV hizmet verene aktarildi.';
  elsif new.status = 'refunded' then
    v_notification_type := 'srv_discount_refunded';
    v_title := 'SRV Iade Edildi';
    v_body := '40 SRV bakiyenize iade edildi.';
  else
    return new;
  end if;

  insert into public.notifications(
    profile_id, notification_type, title, body,
    route, route_params, is_read, created_at
  ) values (
    new.customer_id, v_notification_type, v_title, v_body,
    '/offers/detail', jsonb_build_object('offer_id', new.offer_id), false, now()
  );

  return new;
end;
$$;

drop trigger if exists on_srv_discount_response_notify on public.srv_discount_requests;

create trigger on_srv_discount_response_notify
  after update of status on public.srv_discount_requests
  for each row
  execute function public.on_srv_discount_response_notify();

-- ============================================================================
-- Notification trigger for loyalty reward earned
-- ============================================================================

create or replace function public.on_srv_loyalty_reward_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.reward_available = true and (old.reward_available is null or old.reward_available = false) then
    insert into public.notifications(
      profile_id, notification_type, title, body,
      route, route_params, is_read, created_at
    ) values (
      new.customer_id, 'srv_loyalty_reward_earned',
      'Sadakat Indirimi Kazandiniz',
      '5 hizmet tamamladiniz! %10 sadakat indirimi hakki kazandiniz.',
      '/srv/loyalty',
      jsonb_build_object('provider_id', new.provider_id),
      false, now()
    );
  end if;
  return new;
end;
$$;

drop trigger if exists on_srv_loyalty_reward_notify on public.srv_loyalty_rewards;

create trigger on_srv_loyalty_reward_notify
  after update of reward_available on public.srv_loyalty_rewards
  for each row
  execute function public.on_srv_loyalty_reward_notify();

-- ============================================================================
-- Notification trigger for campaign events
-- ============================================================================

create or replace function public.on_campaign_status_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile_id uuid;
begin
  -- Resolve provider's profile_id
  select profile_id into v_profile_id
  from public.provider_profiles
  where id = new.provider_id;

  if v_profile_id is null then
    return new;
  end if;

  if new.status = 'active' and (old.status != 'active' or old is null) then
    insert into public.notifications(
      profile_id, notification_type, title, body,
      route, route_params, is_read, created_at
    ) values (
      v_profile_id, 'srv_campaign_created',
      'Kampanya Yayinda',
      '"' || new.title || '" kampanyasi yayina alindi.',
      '/provider/campaigns',
      jsonb_build_object('campaign_id', new.id),
      false, now()
    );
  end if;

  return new;
end;
$$;

drop trigger if exists on_campaign_status_notify on public.campaigns;

create trigger on_campaign_status_notify
  after insert or update of status on public.campaigns
  for each row
  execute function public.on_campaign_status_notify();
