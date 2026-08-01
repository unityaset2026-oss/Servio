-- Allow admins and service_role-backed admin actions to manage notification tokens.

create policy "Admin can manage all notification tokens"
  on public.notification_tokens
  for all
  using (public.is_admin())
  with check (public.is_admin());
