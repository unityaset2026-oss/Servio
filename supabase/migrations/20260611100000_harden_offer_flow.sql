-- Aynı hizmet veren aynı talebe birden fazla aktif/pending teklif açamasın.
CREATE UNIQUE INDEX IF NOT EXISTS idx_offers_unique_provider_job
  ON public.offers(job_id, provider_id)
  WHERE status IN ('pending', 'accepted');

-- Listeleme performansı.
CREATE INDEX IF NOT EXISTS idx_offers_job_status
  ON public.offers(job_id, status);

CREATE INDEX IF NOT EXISTS idx_offers_provider_status
  ON public.offers(provider_id, status);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'offers_price_positive'
      AND conrelid = 'public.offers'::regclass
  ) THEN
    ALTER TABLE public.offers
      ADD CONSTRAINT offers_price_positive CHECK (price > 0);
  END IF;
END $$;

DROP POLICY IF EXISTS "Provider can insert offers" ON public.offers;

CREATE POLICY "Provider can insert offers" ON public.offers
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.provider_profiles pp
      JOIN public.jobs j ON j.id = offers.job_id
      WHERE pp.id = offers.provider_id
        AND pp.profile_id = auth.uid()
        AND pp.verification_status = 'approved'
        AND pp.category_id = j.category_id
        AND j.status IN ('pending', 'offered')
    )
  );

-- RPC: Teklif Oluşturma
-- Teklif insert + job status update tek transaction içinde yapılır.
CREATE OR REPLACE FUNCTION public.create_offer(
  p_job_id uuid,
  p_provider_id uuid,
  p_price numeric,
  p_description text DEFAULT NULL,
  p_estimated_duration text DEFAULT NULL
)
RETURNS public.offers
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_job public.jobs;
  v_provider public.provider_profiles;
  v_offer public.offers;
BEGIN
  IF p_price IS NULL OR p_price <= 0 THEN
    RAISE EXCEPTION 'invalid_offer_price';
  END IF;

  SELECT * INTO v_provider
  FROM public.provider_profiles
  WHERE id = p_provider_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'provider_not_found';
  END IF;

  IF v_provider.profile_id <> auth.uid() THEN
    RAISE EXCEPTION 'not_provider_owner';
  END IF;

  IF v_provider.verification_status <> 'approved' THEN
    RAISE EXCEPTION 'provider_not_approved';
  END IF;

  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = p_job_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'job_not_found';
  END IF;

  IF v_job.status NOT IN ('pending', 'offered') THEN
    RAISE EXCEPTION 'job_not_open_for_offers';
  END IF;

  IF v_provider.category_id <> v_job.category_id THEN
    RAISE EXCEPTION 'provider_category_mismatch';
  END IF;

  INSERT INTO public.offers (
    job_id,
    provider_id,
    price,
    description,
    estimated_duration
  )
  VALUES (
    p_job_id,
    p_provider_id,
    p_price,
    NULLIF(BTRIM(p_description), ''),
    NULLIF(BTRIM(p_estimated_duration), '')
  )
  RETURNING * INTO v_offer;

  IF v_job.status = 'pending' THEN
    UPDATE public.jobs
    SET status = 'offered', updated_at = now()
    WHERE id = p_job_id;
  END IF;

  RETURN v_offer;
END;
$$;

GRANT EXECUTE ON FUNCTION public.create_offer(uuid, uuid, numeric, text, text)
  TO authenticated;

-- RPC: Teklif Kabul Etme
-- Kabul işlemi çoklu update gerektirdiği için client tarafında ayrı ayrı update yapmak 
-- yerine Supabase RPC önerilir.

CREATE OR REPLACE FUNCTION public.accept_offer(p_offer_id uuid)
RETURNS public.offers
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_offer public.offers;
  v_job public.jobs;
BEGIN
  -- Teklifi kilitleyerek al
  SELECT * INTO v_offer
  FROM public.offers
  WHERE id = p_offer_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'offer_not_found';
  END IF;

  -- İlgili işi kilitleyerek al
  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = v_offer.job_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'job_not_found';
  END IF;

  -- Yetki kontrolü: Sadece iş sahibi kabul edebilir
  IF v_job.customer_id <> auth.uid() THEN
    RAISE EXCEPTION 'not_job_owner';
  END IF;

  -- İş durumu kontrolü: Sadece açık işler için kabul yapılabilir
  IF v_job.status NOT IN ('pending', 'offered') THEN
    RAISE EXCEPTION 'job_not_open_for_acceptance';
  END IF;

  -- Teklif durumu kontrolü: Sadece beklemedeki teklif kabul edilebilir
  IF v_offer.status <> 'pending' THEN
    RAISE EXCEPTION 'offer_not_pending';
  END IF;

  -- 1. Diğer beklemedeki teklifleri reddet
  UPDATE public.offers
  SET status = 'rejected', updated_at = now()
  WHERE job_id = v_offer.job_id
    AND id <> v_offer.id
    AND status = 'pending';

  -- 2. Seçilen teklifi kabul et
  UPDATE public.offers
  SET status = 'accepted', updated_at = now()
  WHERE id = v_offer.id
  RETURNING * INTO v_offer;

  -- 3. İş durumunu kabul edildi yap
  UPDATE public.jobs
  SET status = 'accepted', updated_at = now()
  WHERE id = v_offer.job_id;

  RETURN v_offer;
END;
$$;

-- RPC yetkilendirmesi
GRANT EXECUTE ON FUNCTION public.accept_offer(uuid) TO authenticated;
