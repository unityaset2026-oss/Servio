-- Migration to allow participants in a job/offer/appointment/conversation 
-- to view each other's profiles.

CREATE POLICY "Users can view profiles of people they have a business relationship with" 
ON public.profiles
FOR SELECT USING (
  -- Users can view profiles of people they share a conversation with
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE (c.customer_id = auth.uid() AND profiles.id IN (SELECT profile_id FROM public.provider_profiles WHERE id = c.provider_id))
    OR (c.provider_id IN (SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()) AND c.customer_id = profiles.id)
  )
  OR
  -- Users can view profiles of people involved in their appointments
  EXISTS (
    SELECT 1 FROM public.appointments a
    WHERE (a.customer_id = auth.uid() AND profiles.id IN (SELECT profile_id FROM public.provider_profiles WHERE id = a.provider_id))
    OR (a.provider_id IN (SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()) AND a.customer_id = profiles.id)
  )
  OR
  -- Users can view profiles of people involved in their offers
  EXISTS (
    SELECT 1 FROM public.offers o
    JOIN public.jobs j ON o.job_id = j.id
    WHERE (j.customer_id = auth.uid() AND profiles.id IN (SELECT profile_id FROM public.provider_profiles WHERE id = o.provider_id))
    OR (o.provider_id IN (SELECT id FROM public.provider_profiles WHERE profile_id = auth.uid()) AND j.customer_id = profiles.id)
  )
);
