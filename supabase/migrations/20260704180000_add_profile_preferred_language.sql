alter table public.profiles
  add column if not exists preferred_language text not null default 'tr';

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'profiles_preferred_language_check'
  ) then
    alter table public.profiles
      add constraint profiles_preferred_language_check
      check (preferred_language in ('tr', 'en'));
  end if;
end $$;

create index if not exists idx_profiles_preferred_language
  on public.profiles(preferred_language);
