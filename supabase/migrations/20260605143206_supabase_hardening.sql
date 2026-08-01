do $$
begin
  if exists (
    select 1
    from (
      select lower(email) as normalized_email
      from public.profiles
      where email is not null
      group by lower(email)
      having count(*) > 1
    ) duplicates
  ) then
    raise exception 'Cannot create unique profile email index while duplicate emails exist';
  end if;
end $$;

drop policy if exists "Users can insert own profile" on public.profiles;

create policy "Users can insert own profile"
  on public.profiles
  for insert
  with check (
    auth.uid() = id
    and role in ('customer', 'provider')
  );

drop policy if exists "Provider can insert own sub merchant"
  on public.provider_sub_merchants;

create policy "Provider can insert own sub merchant"
  on public.provider_sub_merchants
  for insert
  with check (
    sub_merchant_status = 'pending'
    and exists (
      select 1
      from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

alter table public.provider_sub_merchants
  alter column sub_merchant_status set default 'pending';

create index if not exists idx_profiles_role
  on public.profiles(role);

create index if not exists idx_provider_profiles_category_id
  on public.provider_profiles(category_id);

create unique index if not exists idx_profiles_email_unique
  on public.profiles(lower(email))
  where email is not null;
