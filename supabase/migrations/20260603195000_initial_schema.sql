create extension if not exists pgcrypto with schema extensions;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text unique not null,
  full_name text not null,
  avatar_url text,
  role text not null check (role in ('customer', 'provider', 'admin')) default 'customer',
  district text,
  city text,
  latitude double precision,
  longitude double precision,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique not null,
  icon text,
  parent_id uuid references public.categories(id) on delete set null,
  sort_order int default 0,
  is_active boolean default true,
  created_at timestamptz default now()
);

create table public.provider_profiles (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid unique not null references public.profiles(id) on delete cascade,
  category_id uuid not null references public.categories(id),
  title text not null,
  description text,
  experience_years int default 0,
  is_verified boolean default false,
  avg_rating numeric(3,2) default 0,
  total_jobs int default 0,
  total_reviews int default 0,
  is_available boolean default true,
  working_districts text[],
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table public.portfolio_items (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id) on delete cascade,
  image_url text not null,
  title text,
  description text,
  sort_order int default 0,
  created_at timestamptz default now()
);

create table public.jobs (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  category_id uuid not null references public.categories(id),
  title text not null,
  description text,
  image_urls text[] default '{}',
  district text,
  city text,
  address text,
  latitude double precision,
  longitude double precision,
  status text not null check (status in ('pending', 'offered', 'accepted', 'in_progress', 'completed', 'cancelled')) default 'pending',
  preferred_date date,
  budget_min numeric(10,2),
  budget_max numeric(10,2),
  is_urgent boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index idx_jobs_title_search on public.jobs using gin(to_tsvector('turkish', title || ' ' || coalesce(description, '')));
create index idx_jobs_status on public.jobs(status);
create index idx_jobs_category_id on public.jobs(category_id);
create index idx_jobs_customer_id on public.jobs(customer_id);

create table public.offers (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  provider_id uuid not null references public.provider_profiles(id),
  price numeric(10,2) not null,
  description text,
  estimated_duration text,
  status text not null check (status in ('pending', 'accepted', 'rejected', 'cancelled')) default 'pending',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index idx_offers_job_id on public.offers(job_id);
create index idx_offers_provider_id on public.offers(provider_id);

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id),
  offer_id uuid not null references public.offers(id),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  scheduled_at timestamptz not null,
  status text not null check (status in ('scheduled', 'in_progress', 'completed', 'cancelled')) default 'scheduled',
  address text,
  note text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index idx_appointments_customer_id on public.appointments(customer_id);
create index idx_appointments_provider_id on public.appointments(provider_id);
create index idx_appointments_scheduled_at on public.appointments(scheduled_at);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  job_id uuid references public.jobs(id) on delete set null,
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  last_message_text text,
  last_message_at timestamptz,
  created_at timestamptz default now()
);

create index idx_conversations_customer_id on public.conversations(customer_id);
create index idx_conversations_provider_id on public.conversations(provider_id);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id),
  text text,
  image_url text,
  is_read boolean default false,
  created_at timestamptz default now()
);

create index idx_messages_conversation_id on public.messages(conversation_id, created_at);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id),
  reviewer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  rating int not null check (rating >= 1 and rating <= 5),
  comment text,
  created_at timestamptz default now()
);

create index idx_reviews_provider_id on public.reviews(provider_id);

create table public.notification_tokens (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  fcm_token text not null,
  platform text not null check (platform in ('ios', 'android')),
  created_at timestamptz default now(),
  unique(profile_id, fcm_token)
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  data jsonb default '{}',
  is_read boolean default false,
  created_at timestamptz default now()
);

create index idx_notifications_profile_id on public.notifications(profile_id, created_at desc);

create table public.provider_sub_merchants (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id) unique,
  sub_merchant_key text unique not null,
  sub_merchant_status text check (sub_merchant_status in ('pending', 'active', 'suspended', 'rejected')) default 'pending',
  name text not null,
  email text not null,
  gsm_number text not null,
  iban text not null,
  tax_office text,
  tax_number text,
  identity_number text,
  legal_company_title text,
  address text,
  district text,
  city text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id),
  offer_id uuid not null references public.offers(id),
  customer_id uuid not null references public.profiles(id),
  provider_id uuid not null references public.provider_profiles(id),
  amount numeric(10,2) not null,
  commission_rate numeric(4,2) default 15.00,
  commission_amount numeric(10,2) generated always as (amount * commission_rate / 100) stored,
  provider_amount numeric(10,2) generated always as (amount * (100 - commission_rate) / 100) stored,
  payment_id text unique,
  payment_transaction_id text unique,
  sub_merchant_key text,
  sub_merchant_price numeric(10,2),
  sub_merchant_payout_rate numeric(4,2) default 85.00,
  sub_merchant_payout_amount numeric(10,2),
  payment_status text not null check (payment_status in ('pending', 'paid', 'transferred', 'refunded', 'partially_refunded', 'failed')) default 'pending',
  paid_at timestamptz,
  transferred_at timestamptz,
  refunded_at timestamptz,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index idx_transactions_job_id on public.transactions(job_id);
create index idx_transactions_customer_id on public.transactions(customer_id);
create index idx_transactions_payment_status on public.transactions(payment_status);

create table public.payout_requests (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.provider_profiles(id),
  transaction_id uuid not null references public.transactions(id),
  amount numeric(10,2) not null,
  iban text not null,
  status text check (status in ('pending', 'processing', 'completed', 'failed')) default 'pending',
  iyzico_payout_id text,
  completed_at timestamptz,
  created_at timestamptz default now()
);

create table public.refund_requests (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.transactions(id),
  job_id uuid not null references public.jobs(id),
  requested_by uuid not null references public.profiles(id),
  reason text not null,
  amount numeric(10,2) not null,
  status text check (status in ('pending', 'approved', 'rejected', 'processed')) default 'pending',
  admin_note text,
  iyzico_refund_id text,
  processed_at timestamptz,
  created_at timestamptz default now()
);

create or replace function public.update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger update_profiles_updated_at before update on public.profiles
  for each row execute function public.update_updated_at_column();

create trigger update_provider_profiles_updated_at before update on public.provider_profiles
  for each row execute function public.update_updated_at_column();

create trigger update_jobs_updated_at before update on public.jobs
  for each row execute function public.update_updated_at_column();

create trigger update_offers_updated_at before update on public.offers
  for each row execute function public.update_updated_at_column();

create trigger update_appointments_updated_at before update on public.appointments
  for each row execute function public.update_updated_at_column();

create trigger update_transactions_updated_at before update on public.transactions
  for each row execute function public.update_updated_at_column();

create trigger update_provider_sub_merchants_updated_at before update on public.provider_sub_merchants
  for each row execute function public.update_updated_at_column();

create or replace function public.handle_appointment_created()
returns trigger as $$
begin
  update public.jobs set status = 'accepted' where id = new.job_id;
  return new;
end;
$$ language plpgsql;

create trigger on_appointment_created after insert on public.appointments
  for each row execute function public.handle_appointment_created();

create or replace function public.handle_job_completed()
returns trigger as $$
begin
  if new.status = 'completed' and old.status != 'completed' then
    update public.provider_profiles
    set total_jobs = total_jobs + 1
    where id in (
      select provider_id from public.offers
      where job_id = new.id and status = 'accepted'
    );
  end if;
  return new;
end;
$$ language plpgsql;

create trigger on_job_completed after update on public.jobs
  for each row execute function public.handle_job_completed();

create or replace function public.update_provider_rating()
returns trigger as $$
begin
  update public.provider_profiles
  set
    avg_rating = (
      select round(avg(rating)::numeric, 2)
      from public.reviews
      where provider_id = new.provider_id
    ),
    total_reviews = (
      select count(*) from public.reviews
      where provider_id = new.provider_id
    )
  where id = new.provider_id;
  return new;
end;
$$ language plpgsql;

create trigger on_review_created after insert on public.reviews
  for each row execute function public.update_provider_rating();
