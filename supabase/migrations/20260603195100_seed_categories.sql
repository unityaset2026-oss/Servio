insert into public.categories (name, slug, icon, sort_order) values
  ('Elektrik', 'elektrik', 'bolt', 1),
  ('Su Tesisatı', 'su-tesisati', 'water_drop', 2),
  ('Klima', 'klima', 'ac_unit', 3),
  ('Kombi & Isıtma', 'kombi-isitma', 'fireplace', 4),
  ('Boyacı', 'boyaci', 'format_paint', 5),
  ('Mobilya & Montaj', 'mobilya-montaj', 'carpenter', 6),
  ('Çilingir', 'cilingir', 'key', 7),
  ('Camcı', 'camci', 'window', 8),
  ('Tadilat', 'tadilat', 'construction', 9),
  ('Bahçe', 'bahce', 'yard', 10),
  ('Temizlik', 'temizlik', 'cleaning_services', 11),
  ('Nakliye', 'nakliye', 'local_shipping', 12),
  ('Elektronik Tamiri', 'elektronik-tamiri', 'devices', 13),
  ('Beyaz Eşya', 'beyaz-esya', 'kitchen', 14),
  ('Bilgisayar & IT', 'bilgisayar-it', 'computer', 15)
on conflict (slug) do update set
  name = excluded.name,
  icon = excluded.icon,
  sort_order = excluded.sort_order,
  is_active = true;
