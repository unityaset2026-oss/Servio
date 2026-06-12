-- Break recursive RLS chains introduced by offer/profile relationship policies.

DROP POLICY IF EXISTS "Providers can read jobs they have offered to" ON public.jobs;
DROP POLICY IF EXISTS "Users can view profiles of people they have a business relationship with" ON public.profiles;

CREATE OR REPLACE FUNCTION public.can_read_job_from_own_offer(p_job_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.offers o
    JOIN public.provider_profiles pp ON pp.id = o.provider_id
    WHERE o.job_id = p_job_id
      AND pp.profile_id = auth.uid()
  );
$$;

GRANT EXECUTE ON FUNCTION public.can_read_job_from_own_offer(uuid) TO authenticated;

CREATE POLICY "Providers can read jobs they have offered to" ON public.jobs
  FOR SELECT USING (public.can_read_job_from_own_offer(jobs.id));

CREATE OR REPLACE FUNCTION public.can_read_business_profile(p_profile_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    EXISTS (
      SELECT 1
      FROM public.conversations c
      JOIN public.provider_profiles pp ON pp.id = c.provider_id
      WHERE (
        c.customer_id = auth.uid()
        AND pp.profile_id = p_profile_id
      )
      OR (
        pp.profile_id = auth.uid()
        AND c.customer_id = p_profile_id
      )
    )
    OR EXISTS (
      SELECT 1
      FROM public.appointments a
      JOIN public.provider_profiles pp ON pp.id = a.provider_id
      WHERE (
        a.customer_id = auth.uid()
        AND pp.profile_id = p_profile_id
      )
      OR (
        pp.profile_id = auth.uid()
        AND a.customer_id = p_profile_id
      )
    )
    OR EXISTS (
      SELECT 1
      FROM public.offers o
      JOIN public.jobs j ON j.id = o.job_id
      JOIN public.provider_profiles pp ON pp.id = o.provider_id
      WHERE (
        j.customer_id = auth.uid()
        AND pp.profile_id = p_profile_id
      )
      OR (
        pp.profile_id = auth.uid()
        AND j.customer_id = p_profile_id
      )
    );
$$;

GRANT EXECUTE ON FUNCTION public.can_read_business_profile(uuid) TO authenticated;

CREATE POLICY "Users can view business profiles" ON public.profiles
  FOR SELECT USING (public.can_read_business_profile(profiles.id));
