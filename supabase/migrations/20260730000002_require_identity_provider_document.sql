begin;

insert into public.provider_document_types
  (code, title, description, icon, is_required, sort_order, is_active)
values
  (
    'identity',
    'Kimlik / Yetkili Belgesi',
    'Kimlik kartınızın ön ve arka yüzü',
    'credit_card',
    true,
    1,
    true
  )
on conflict (code) do update set
  title = excluded.title,
  description = excluded.description,
  icon = excluded.icon,
  is_required = true,
  sort_order = excluded.sort_order,
  is_active = true,
  updated_at = now();

commit;
