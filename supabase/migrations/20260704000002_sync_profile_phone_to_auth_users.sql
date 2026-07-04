-- Keep phone/password login working while OTP is disabled. The application
-- stores phone numbers on profiles, but Supabase Auth validates phone login
-- against auth.users.phone.
create or replace function public.sync_auth_user_phone_from_profile()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  normalized_phone text;
  auth_phone text;
begin
  normalized_phone := regexp_replace(coalesce(new.phone, ''), '\D', '', 'g');

  if normalized_phone like '90%' and length(normalized_phone) = 12 then
    normalized_phone := substring(normalized_phone from 3);
  elsif normalized_phone like '0%' and length(normalized_phone) = 11 then
    normalized_phone := substring(normalized_phone from 2);
  end if;

  if normalized_phone !~ '^5[0-9]{9}$' then
    return new;
  end if;

  auth_phone := '+90' || normalized_phone;

  if exists (
    select 1
    from auth.users u
    where u.phone = auth_phone
      and u.id <> new.id
  ) then
    return new;
  end if;

  update auth.users
  set
    phone = auth_phone,
    phone_confirmed_at = coalesce(phone_confirmed_at, now()),
    updated_at = now()
  where id = new.id
    and (phone is null or phone = '' or phone = auth_phone);

  return new;
end;
$$;

drop trigger if exists profiles_sync_auth_phone on public.profiles;

create trigger profiles_sync_auth_phone
after insert or update of phone on public.profiles
for each row
execute function public.sync_auth_user_phone_from_profile();

update auth.users u
set
  phone = '+90' || regexp_replace(coalesce(p.phone, ''), '\D', '', 'g'),
  phone_confirmed_at = coalesce(u.phone_confirmed_at, now()),
  updated_at = now()
from public.profiles p
where p.id = u.id
  and regexp_replace(coalesce(p.phone, ''), '\D', '', 'g') ~ '^5[0-9]{9}$'
  and (u.phone is null or u.phone = '')
  and not exists (
    select 1
    from auth.users other_user
    where other_user.phone = '+90' || regexp_replace(coalesce(p.phone, ''), '\D', '', 'g')
      and other_user.id <> u.id
  );
