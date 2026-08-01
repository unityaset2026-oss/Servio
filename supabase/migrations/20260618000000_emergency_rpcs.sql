-- ═══════════════════════════════════════════════
-- Emergency RPCs: server-side dispatch & atomic accept
-- ═══════════════════════════════════════════════

-- ---------------------------------------------------------------------------
-- Helper: Haversine distance in kilometres
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.haversine_km(
  lat1 double precision,
  lon1 double precision,
  lat2 double precision,
  lon2 double precision
)
RETURNS double precision
LANGUAGE sql
IMMUTABLE
PARALLEL SAFE
AS $$
  SELECT 6371.0 * 2.0 * asin(sqrt(
    pow(sin(radians(($3 - $1) / 2.0)), 2) +
    cos(radians($1)) * cos(radians($3)) *
    pow(sin(radians(($4 - $2) / 2.0)), 2)
  ));
$$;

-- ---------------------------------------------------------------------------
-- RPC: get_nearby_emergency_jobs
--
-- Server-enforced proximity query. Clients cannot bypass distance filtering
-- because the filter runs inside SECURITY DEFINER function.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_nearby_emergency_jobs(
  p_category_id   uuid,
  p_latitude      double precision,
  p_longitude     double precision,
  p_max_radius_km double precision DEFAULT 10.0,
  p_city          text DEFAULT NULL,
  p_limit         integer DEFAULT 20
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  result jsonb;
BEGIN
  SELECT jsonb_agg(j.j)
  INTO result
  FROM (
    SELECT to_jsonb(jobs.*) AS j,
           public.haversine_km(
             p_latitude, p_longitude,
             jobs.latitude, jobs.longitude
           ) AS distance_km
    FROM public.jobs
    WHERE jobs.is_urgent = true
      AND jobs.category_id = p_category_id
      AND jobs.status = 'pending'
      AND jobs.latitude IS NOT NULL
      AND jobs.longitude IS NOT NULL
      AND public.haversine_km(
            p_latitude, p_longitude,
            jobs.latitude, jobs.longitude
          ) <= p_max_radius_km
      AND (p_city IS NULL OR jobs.city = p_city)
    ORDER BY jobs.created_at DESC
    LIMIT p_limit
  ) j;

  -- If result is NULL (no rows), return empty array.
  RETURN coalesce(result, '[]'::jsonb);
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_nearby_emergency_jobs(
  uuid, double precision, double precision, double precision, text, integer
) TO authenticated;

-- ---------------------------------------------------------------------------
-- RPC: accept_emergency_call
--
-- Atomic emergency accept. Locks the job row (FOR UPDATE) so only one provider
-- can win the race. Creates an accepted offer and transitions the job to
-- 'accepted' in a single transaction.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_emergency_call(
  p_job_id       uuid,
  p_provider_id  uuid,
  p_price        numeric,
  p_description  text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_job       public.jobs;
  v_provider  public.provider_profiles;
  v_offer     public.offers;
BEGIN
  -- Price must be positive.
  IF p_price IS NULL OR p_price <= 0 THEN
    RAISE EXCEPTION 'invalid_offer_price';
  END IF;

  -- Lock and validate provider.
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

  -- Lock and validate job (this is the race-condition gate).
  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = p_job_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'job_not_found';
  END IF;

  -- Only pending emergency jobs can be accepted atomically.
  IF v_job.is_urgent IS NOT TRUE THEN
    RAISE EXCEPTION 'not_emergency_job';
  END IF;

  IF v_job.status <> 'pending' THEN
    RAISE EXCEPTION 'emergency_job_already_taken';
  END IF;

  IF v_provider.category_id <> v_job.category_id THEN
    RAISE EXCEPTION 'provider_category_mismatch';
  END IF;

  -- Create the offer with 'accepted' status directly (no pending phase).
  INSERT INTO public.offers (
    job_id,
    provider_id,
    price,
    description,
    status
  )
  VALUES (
    p_job_id,
    p_provider_id,
    p_price,
    NULLIF(BTRIM(p_description), ''),
    'accepted'
  )
  RETURNING * INTO v_offer;

  -- Immediately accept the job so no other provider can claim it.
  UPDATE public.jobs
  SET status = 'accepted', updated_at = now()
  WHERE id = p_job_id;

  RETURN jsonb_build_object(
    'offer', row_to_json(v_offer.*)::jsonb,
    'job_id', p_job_id,
    'accepted', true
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.accept_emergency_call(
  uuid, uuid, numeric, text
) TO authenticated;

-- ---------------------------------------------------------------------------
-- Index: speed up distance pre-filter by excluding rows without coordinates
-- ---------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_jobs_urgent_coords
  ON public.jobs(is_urgent, status, latitude, longitude)
  WHERE is_urgent = true AND status = 'pending' AND latitude IS NOT NULL;
