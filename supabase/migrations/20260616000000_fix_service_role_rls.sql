-- Fix: service_role bypass for admin RLS policies
-- The is_admin() function uses auth.uid() which is null for service_role requests.
-- This prevents admin panel server actions from updating tables via service_role key.
-- Solution: is_admin() now also returns true when the request comes from service_role.

create or replace function public.is_admin()
returns boolean as $$
  select coalesce(auth.role() = 'service_role', false)
  or exists (
    select 1 from public.profiles
    where id = auth.uid()
    and role = 'admin'
  );
$$ language sql stable security definer set search_path = public;
