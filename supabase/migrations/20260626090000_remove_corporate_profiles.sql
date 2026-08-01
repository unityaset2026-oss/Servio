-- Remove corporate customer support from the live schema.
--
-- Product decision:
-- - Existing corporate customers become individual customers.
-- - New profiles may only use customer_type = 'individual' or NULL.
-- - The corporate profile table is no longer part of the application schema.

begin;

update public.profiles
set customer_type = 'individual'
where customer_type = 'corporate';

alter table public.profiles
  drop constraint if exists profiles_customer_type_check;

alter table public.profiles
  add constraint profiles_customer_type_check
  check (customer_type is null or customer_type = 'individual');

drop table if exists public.corporate_profiles cascade;

commit;
