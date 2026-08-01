-- Prevent providers from creating a new offer on the same job
-- unless their previous offer was cancelled.
--
-- Strategy:
-- 1. Extend the partial unique index to cover 'rejected' as well.
-- 2. Update create_offer RPC to explicitly check for any non-cancelled
--    existing offer before inserting.

begin;

-- Drop old partial unique index (covers pending, accepted only)
drop index if exists public.idx_offers_unique_provider_job;

-- Recreate covering pending, accepted, and rejected as well.
-- Only cancelled offers allow re-offering.
create unique index if not exists idx_offers_unique_provider_job
  on public.offers(job_id, provider_id)
  where status in ('pending', 'accepted', 'rejected');

-- Update the create_offer RPC to include an explicit duplicate-prevention check
-- with a clear error message.
create or replace function public.create_offer(
  p_job_id uuid,
  p_provider_id uuid,
  p_price double precision,
  p_description text default null,
  p_estimated_duration text default null
) returns public.offers
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  v_job jobs%rowtype;
  v_provider provider_profiles%rowtype;
  v_existing_offer offers%rowtype;
  v_offer offers%rowtype;
begin
  -- Validate price
  if p_price is null or p_price <= 0 then
    raise sqlstate 'PT400' using
      message = 'Teklif tutarı sıfırdan büyük olmalıdır.',
      errcode = 'invalid_offer_price';
  end if;

  -- Lock and validate provider profile
  select * into v_provider
  from provider_profiles
  where id = p_provider_id
  for update;

  if not found then
    raise sqlstate 'PT404' using
      message = 'Hizmet veren profili bulunamadı.',
      errcode = 'provider_not_found';
  end if;

  if v_provider.profile_id != auth.uid() then
    raise sqlstate 'PT403' using
      message = 'Bu hizmet veren profili size ait değil.',
      errcode = 'not_provider_owner';
  end if;

  if v_provider.verification_status != 'approved' then
    raise sqlstate 'PT403' using
      message = 'Hizmet veren profiliniz henüz onaylanmadı.',
      errcode = 'provider_not_approved';
  end if;

  -- Lock and validate job
  select * into v_job
  from jobs
  where id = p_job_id
  for update;

  if not found then
    raise sqlstate 'PT404' using
      message = 'Talep bulunamadı.',
      errcode = 'job_not_found';
  end if;

  if v_job.status not in ('pending', 'offered') then
    raise sqlstate 'PT400' using
      message = 'Bu talep artık teklife açık değil.',
      errcode = 'job_not_open_for_offers';
  end if;

  if v_provider.category_id != v_job.category_id then
    raise sqlstate 'PT400' using
      message = 'Hizmet kategoriniz bu taleple uyuşmuyor.',
      errcode = 'provider_category_mismatch';
  end if;

  -- Check for existing non-cancelled offer on the same job
  select * into v_existing_offer
  from offers
  where job_id = p_job_id
    and provider_id = p_provider_id
    and status != 'cancelled'
  for update;

  if found then
    raise sqlstate 'PT409' using
      message = 'Bu talebe zaten teklif verdiniz. Yeni teklif vermek için önce teklifinizi iptal edin.',
      errcode = 'duplicate_offer_blocked';
  end if;

  -- Insert offer
  insert into offers (
    job_id,
    provider_id,
    price,
    description,
    estimated_duration
  ) values (
    p_job_id,
    p_provider_id,
    p_price,
    nullif(btrim(p_description), ''),
    nullif(btrim(p_estimated_duration), '')
  )
  returning * into v_offer;

  -- If job was pending, move to offered
  if v_job.status = 'pending' then
    update jobs set status = 'offered' where id = p_job_id;
  end if;

  return v_offer;
end;
$$;

commit;
