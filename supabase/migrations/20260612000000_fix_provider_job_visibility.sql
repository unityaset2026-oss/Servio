-- Providers should be able to read jobs they have submitted offers for, 
-- regardless of the job's current status (accepted, in_progress, etc.).

CREATE POLICY "Providers can read jobs they have offered to" ON public.jobs
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.offers o
      JOIN public.provider_profiles pp ON o.provider_id = pp.id
      WHERE o.job_id = jobs.id
      AND pp.profile_id = auth.uid()
    )
  );
