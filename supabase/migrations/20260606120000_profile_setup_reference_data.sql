create table if not exists public.cities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique not null,
  plate_code text,
  sort_order int default 0,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.districts (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  name text not null,
  slug text not null,
  sort_order int default 0,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(city_id, slug)
);

create table if not exists public.service_regions (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  district_id uuid references public.districts(id) on delete cascade,
  sort_order int default 0,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique(city_id, district_id)
);

create table if not exists public.provider_document_types (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  title text not null,
  description text,
  icon text,
  is_required boolean default true,
  sort_order int default 0,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.provider_documents (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id) on delete cascade,
  document_type_id uuid references public.provider_document_types(id) on delete set null,
  document_type text,
  file_url text not null,
  status text not null check (status in ('pending', 'approved', 'rejected')) default 'pending',
  admin_note text,
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz,
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  check (document_type_id is not null or document_type is not null)
);

create index if not exists idx_districts_city_id
  on public.districts(city_id);

create index if not exists idx_service_regions_city_id
  on public.service_regions(city_id);

create index if not exists idx_service_regions_district_id
  on public.service_regions(district_id);

create index if not exists idx_provider_documents_provider_id
  on public.provider_documents(provider_id);

create trigger update_cities_updated_at
  before update on public.cities
  for each row execute function public.update_updated_at_column();

create trigger update_districts_updated_at
  before update on public.districts
  for each row execute function public.update_updated_at_column();

create trigger update_service_regions_updated_at
  before update on public.service_regions
  for each row execute function public.update_updated_at_column();

create trigger update_provider_document_types_updated_at
  before update on public.provider_document_types
  for each row execute function public.update_updated_at_column();

create trigger update_provider_documents_updated_at
  before update on public.provider_documents
  for each row execute function public.update_updated_at_column();

alter table public.cities enable row level security;
alter table public.districts enable row level security;
alter table public.service_regions enable row level security;
alter table public.provider_document_types enable row level security;
alter table public.provider_documents enable row level security;

create policy "Anyone can read cities"
  on public.cities
  for select
  using (true);

create policy "Admin can manage cities"
  on public.cities
  for all
  using (public.is_admin())
  with check (public.is_admin());

create policy "Anyone can read districts"
  on public.districts
  for select
  using (true);

create policy "Admin can manage districts"
  on public.districts
  for all
  using (public.is_admin())
  with check (public.is_admin());

create policy "Anyone can read service regions"
  on public.service_regions
  for select
  using (true);

create policy "Admin can manage service regions"
  on public.service_regions
  for all
  using (public.is_admin())
  with check (public.is_admin());

create policy "Anyone can read provider document types"
  on public.provider_document_types
  for select
  using (true);

create policy "Admin can manage provider document types"
  on public.provider_document_types
  for all
  using (public.is_admin())
  with check (public.is_admin());

create policy "Provider can read own documents"
  on public.provider_documents
  for select
  using (
    public.is_admin()
    or exists (
      select 1
      from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Provider can insert own documents"
  on public.provider_documents
  for insert
  with check (
    exists (
      select 1
      from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Provider can update own pending documents"
  on public.provider_documents
  for update
  using (
    status = 'pending'
    and exists (
      select 1
      from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  )
  with check (
    status = 'pending'
    and exists (
      select 1
      from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Admin can manage provider documents"
  on public.provider_documents
  for all
  using (public.is_admin())
  with check (public.is_admin());

insert into public.cities (name, slug, plate_code, sort_order) values
  ('İstanbul', 'istanbul', '34', 1)
on conflict (slug) do update set
  name = excluded.name,
  plate_code = excluded.plate_code,
  sort_order = excluded.sort_order,
  is_active = true;

with city as (
  select id from public.cities where slug = 'istanbul'
)
insert into public.districts (city_id, name, slug, sort_order)
select city.id, district.name, district.slug, district.sort_order
from city
cross join (
  values
    ('Adalar', 'adalar', 1),
    ('Arnavutköy', 'arnavutkoy', 2),
    ('Ataşehir', 'atasehir', 3),
    ('Avcılar', 'avcilar', 4),
    ('Bağcılar', 'bagcilar', 5),
    ('Bahçelievler', 'bahcelievler', 6),
    ('Bakırköy', 'bakirkoy', 7),
    ('Başakşehir', 'basaksehir', 8),
    ('Bayrampaşa', 'bayrampasa', 9),
    ('Beşiktaş', 'besiktas', 10),
    ('Beykoz', 'beykoz', 11),
    ('Beylikdüzü', 'beylikduzu', 12),
    ('Beyoğlu', 'beyoglu', 13),
    ('Büyükçekmece', 'buyukcekmece', 14),
    ('Çatalca', 'catalca', 15),
    ('Çekmeköy', 'cekmekoy', 16),
    ('Esenler', 'esenler', 17),
    ('Esenyurt', 'esenyurt', 18),
    ('Eyüpsultan', 'eyupsultan', 19),
    ('Fatih', 'fatih', 20),
    ('Gaziosmanpaşa', 'gaziosmanpasa', 21),
    ('Güngören', 'gungoren', 22),
    ('Kadıköy', 'kadikoy', 23),
    ('Kağıthane', 'kagithane', 24),
    ('Kartal', 'kartal', 25),
    ('Küçükçekmece', 'kucukcekmece', 26),
    ('Maltepe', 'maltepe', 27),
    ('Pendik', 'pendik', 28),
    ('Sancaktepe', 'sancaktepe', 29),
    ('Sarıyer', 'sariyer', 30),
    ('Silivri', 'silivri', 31),
    ('Sultanbeyli', 'sultanbeyli', 32),
    ('Sultangazi', 'sultangazi', 33),
    ('Şile', 'sile', 34),
    ('Şişli', 'sisli', 35),
    ('Tuzla', 'tuzla', 36),
    ('Ümraniye', 'umraniye', 37),
    ('Üsküdar', 'uskudar', 38),
    ('Zeytinburnu', 'zeytinburnu', 39)
) as district(name, slug, sort_order)
on conflict (city_id, slug) do update set
  name = excluded.name,
  sort_order = excluded.sort_order,
  is_active = true;

insert into public.service_regions (city_id, district_id, sort_order)
select d.city_id, d.id, d.sort_order
from public.districts d
join public.cities c on c.id = d.city_id
where c.slug = 'istanbul'
on conflict (city_id, district_id) do update set
  sort_order = excluded.sort_order,
  is_active = true;

insert into public.provider_document_types
  (code, title, description, icon, is_required, sort_order)
values
  ('identity', 'Kimlik / Yetkili Belgesi', 'Kimlik kartınızın ön ve arka yüzü', 'credit_card', true, 1),
  ('tax_certificate', 'Vergi Levhası', 'Güncel vergi levhası kopyası', 'description', true, 2),
  ('professional_certificate', 'Mesleki Belge', 'Ustalık veya yeterlilik belgesi', 'workspace_premium', true, 3),
  ('vehicle_license', 'Araç Ruhsatı', 'Araç hizmetleri için gerekli', 'directions_car', false, 4),
  ('insurance', 'Sigorta Poliçesi', 'Mesleki sorumluluk sigortası', 'shield', false, 5)
on conflict (code) do update set
  title = excluded.title,
  description = excluded.description,
  icon = excluded.icon,
  is_required = excluded.is_required,
  sort_order = excluded.sort_order,
  is_active = true;
