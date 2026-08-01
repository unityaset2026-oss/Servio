-- Allows OTP-disabled phone login for accounts whose Supabase Auth identity
-- was originally created with email/password while the phone lives on profiles.
create or replace function public.get_login_email_by_phone(phone_number text)
returns text
language sql
security definer
set search_path = public
as $$
  select p.email
  from public.profiles p
  where p.phone = phone_number
    and p.email is not null
  limit 1
$$;

revoke all on function public.get_login_email_by_phone(text) from public;
grant execute on function public.get_login_email_by_phone(text) to anon, authenticated;
