-- ============================================================================
-- Expand evaluate_srv_transaction_risk with broader fraud detection rules
-- ============================================================================

create or replace function public.evaluate_srv_transaction_risk(
  p_transaction_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tx record;
  v_recent_count int;
  v_new_account_count int;
  v_risk_reasons text[] := '{}';
begin
  select * into v_tx
  from public.srv_points_transactions
  where id = p_transaction_id;

  if not found then
    return jsonb_build_object(
      'is_suspicious', false,
      'risk_reasons', '[]'::jsonb,
      'not_found', true
    );
  end if;

  -- Rule 1: Same customer → same provider, more than 3 discount transfers in 30 days
  if v_tx.transaction_type = 'discount_transfer_hold' then
    select count(*) into v_recent_count
    from public.srv_points_transactions
    where from_profile_id = v_tx.from_profile_id
      and transaction_type = 'discount_transfer_hold'
      and created_at > (now() - interval '30 days');

    if v_recent_count > 3 then
      v_risk_reasons := array_append(v_risk_reasons,
        'Ayni musteri son 30 gunde ' || v_recent_count || ' indirim transferi yapti.');
    end if;
  end if;

  -- Rule 2: Same provider receiving SRV from many new accounts in short period
  if v_tx.to_provider_id is not null then
    select count(distinct from_profile_id) into v_recent_count
    from public.srv_points_transactions
    where to_provider_id = v_tx.to_provider_id
      and to_profile_id is null
      and transaction_type in (
        'discount_transfer_release', 'provider_satisfaction_bonus'
      )
      and created_at > (now() - interval '24 hours');

    if v_recent_count > 10 then
      v_risk_reasons := array_append(v_risk_reasons,
        'Ayni provider son 24 saatte ' || v_recent_count || ' farkli hesaptan SRV aldi.');
    end if;
  end if;

  -- Rule 3: High SRV transfer on low-amount jobs (heuristic via points_amount)
  if v_tx.transaction_type = 'discount_transfer_hold' and v_tx.points_amount >= 40 then
    if exists (
      select 1 from public.jobs j
      join public.offers o on o.job_id = j.id
      where j.id = v_tx.job_id
        and (j.budget_max is null or j.budget_max < 200)
    ) then
      v_risk_reasons := array_append(v_risk_reasons,
        'Dusuk tutarli iste yuksek SRV transferi.');
    end if;
  end if;

  -- Rule 4: Unusually frequent satisfaction bonuses (same provider, short time)
  if v_tx.transaction_type = 'provider_satisfaction_bonus' then
    select count(*) into v_recent_count
    from public.srv_points_transactions
    where to_provider_id = v_tx.to_provider_id
      and transaction_type = 'provider_satisfaction_bonus'
      and created_at > (now() - interval '1 hour');

    if v_recent_count > 3 then
      v_risk_reasons := array_append(v_risk_reasons,
        '1 saat icinde ' || v_recent_count || ' memnuniyet bonusu. Olagan disi.');
    end if;
  end if;

  -- Mark as suspicious if any risk found
  if array_length(v_risk_reasons, 1) > 0 then
    update public.srv_points_transactions
    set risk_flag = true,
        risk_reason = array_to_string(v_risk_reasons, ' | '),
        status = 'under_review'
    where id = p_transaction_id;
  end if;

  return jsonb_build_object(
    'is_suspicious', coalesce(array_length(v_risk_reasons, 1), 0) > 0,
    'risk_reasons', to_jsonb(v_risk_reasons)
  );
end;
$$;
