create or replace function public.get_login_email_by_phone(phone_number text)
returns text
language sql
security definer
set search_path = public
as $$
  with input as (
    select regexp_replace(coalesce(phone_number, ''), '\D', '', 'g') as digits
  )
  select p.email
  from public.profiles p
  cross join input i
  where p.email is not null
    and regexp_replace(coalesce(p.phone, ''), '\D', '', 'g') in (
      i.digits,
      '0' || i.digits,
      '90' || i.digits
    )
  limit 1
$$;

revoke all on function public.get_login_email_by_phone(text) from public;
grant execute on function public.get_login_email_by_phone(text) to anon, authenticated;
