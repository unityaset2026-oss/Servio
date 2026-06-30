do $$
begin
  if not exists (
    select 1 from pg_type
    where typnamespace = 'public'::regnamespace
      and typname = 'review_target_type'
  ) then
    create type public.review_target_type as enum ('provider', 'customer');
  end if;
end $$;

alter table public.reviews
  add column if not exists target_type public.review_target_type,
  add column if not exists reviewee_id uuid references public.profiles(id),
  add column if not exists updated_at timestamptz,
  add column if not exists hidden_at timestamptz,
  add column if not exists hidden_by uuid references public.profiles(id),
  add column if not exists moderation_note text;

alter table public.reviews
  alter column provider_id drop not null;

update public.reviews
set target_type = 'provider'
where target_type is null;

update public.reviews r
set reviewee_id = pp.profile_id
from public.provider_profiles pp
where r.reviewee_id is null
  and r.provider_id = pp.id;

alter table public.reviews
  alter column target_type set not null,
  alter column reviewee_id set not null;

alter table public.reviews
  drop constraint if exists unique_review_job;

alter table public.reviews
  add constraint reviews_unique_job_reviewer_target
  unique (job_id, reviewer_id, target_type);

alter table public.reviews
  drop constraint if exists reviews_rating_range;

alter table public.reviews
  add constraint reviews_rating_range
  check (rating between 1 and 5);

alter table public.reviews
  drop constraint if exists reviews_no_self_review;

alter table public.reviews
  add constraint reviews_no_self_review
  check (reviewer_id <> reviewee_id);

create index if not exists idx_reviews_reviewee_target_created
  on public.reviews(reviewee_id, target_type, created_at desc)
  where hidden_at is null;

create index if not exists idx_reviews_job_target
  on public.reviews(job_id, target_type);

alter table public.profiles
  add column if not exists customer_avg_rating numeric(3,2) not null default 0,
  add column if not exists customer_total_reviews int not null default 0;

create or replace function public.refresh_provider_rating(p_provider_id uuid)
returns void as $$
begin
  update public.provider_profiles
  set
    avg_rating = (
      select coalesce(round(avg(rating)::numeric, 2), 0)
      from public.reviews
      where provider_id = p_provider_id
        and target_type = 'provider'
        and hidden_at is null
    ),
    total_reviews = (
      select count(*)
      from public.reviews
      where provider_id = p_provider_id
        and target_type = 'provider'
        and hidden_at is null
    )
  where id = p_provider_id;
end;
$$ language plpgsql security definer set search_path = public;

create or replace function public.refresh_customer_rating(p_profile_id uuid)
returns void as $$
begin
  update public.profiles
  set
    customer_avg_rating = (
      select coalesce(round(avg(rating)::numeric, 2), 0)
      from public.reviews
      where reviewee_id = p_profile_id
        and target_type = 'customer'
        and hidden_at is null
    ),
    customer_total_reviews = (
      select count(*)
      from public.reviews
      where reviewee_id = p_profile_id
        and target_type = 'customer'
        and hidden_at is null
    )
  where id = p_profile_id;
end;
$$ language plpgsql security definer set search_path = public;

create or replace function public.update_review_rating_aggregates()
returns trigger as $$
begin
  if TG_OP in ('UPDATE', 'DELETE') then
    if old.target_type = 'provider' and old.provider_id is not null then
      perform public.refresh_provider_rating(old.provider_id);
    elsif old.target_type = 'customer' then
      perform public.refresh_customer_rating(old.reviewee_id);
    end if;
  end if;

  if TG_OP in ('INSERT', 'UPDATE') then
    if new.target_type = 'provider' and new.provider_id is not null then
      perform public.refresh_provider_rating(new.provider_id);
    elsif new.target_type = 'customer' then
      perform public.refresh_customer_rating(new.reviewee_id);
    end if;
  end if;

  return coalesce(new, old);
end;
$$ language plpgsql security definer set search_path = public;

drop trigger if exists on_review_created on public.reviews;
drop trigger if exists on_review_deleted on public.reviews;
drop trigger if exists on_review_updated on public.reviews;

create trigger on_review_created
  after insert on public.reviews
  for each row execute function public.update_review_rating_aggregates();

create trigger on_review_updated
  after update on public.reviews
  for each row execute function public.update_review_rating_aggregates();

create trigger on_review_deleted
  after delete on public.reviews
  for each row execute function public.update_review_rating_aggregates();

update public.provider_profiles pp
set
  avg_rating = (
    select coalesce(round(avg(r.rating)::numeric, 2), 0)
    from public.reviews r
    where r.provider_id = pp.id
      and r.target_type = 'provider'
      and r.hidden_at is null
  ),
  total_reviews = (
    select count(*)
    from public.reviews r
    where r.provider_id = pp.id
      and r.target_type = 'provider'
      and r.hidden_at is null
  );

update public.profiles p
set
  customer_avg_rating = (
    select coalesce(round(avg(r.rating)::numeric, 2), 0)
    from public.reviews r
    where r.reviewee_id = p.id
      and r.target_type = 'customer'
      and r.hidden_at is null
  ),
  customer_total_reviews = (
    select count(*)
    from public.reviews r
    where r.reviewee_id = p.id
      and r.target_type = 'customer'
      and r.hidden_at is null
  );

drop policy if exists "Anyone can read reviews" on public.reviews;
drop policy if exists "Customer can insert review for own completed job" on public.reviews;
drop policy if exists "Admin can delete reviews" on public.reviews;
drop policy if exists "Anyone can read visible provider reviews" on public.reviews;
drop policy if exists "Related users can read visible customer reviews" on public.reviews;
drop policy if exists "Customer can review provider for own completed job" on public.reviews;
drop policy if exists "Provider can review customer for own completed job" on public.reviews;
drop policy if exists "Admin can moderate reviews" on public.reviews;
drop policy if exists "Admin can delete reviews" on public.reviews;

create policy "Anyone can read visible provider reviews" on public.reviews
  for select using (
    target_type = 'provider'
    and hidden_at is null
  );

create policy "Related users can read visible customer reviews" on public.reviews
  for select using (
    public.is_admin()
    or (
      target_type = 'customer'
      and hidden_at is null
      and (reviewer_id = auth.uid() or reviewee_id = auth.uid())
    )
  );

create policy "Customer can review provider for own completed job" on public.reviews
  for insert with check (
    reviewer_id = auth.uid()
    and target_type = 'provider'
    and provider_id is not null
    and hidden_at is null
    and exists (
      select 1
      from public.jobs j
      join public.offers o on o.job_id = j.id
      join public.provider_profiles pp on pp.id = o.provider_id
      where j.id = reviews.job_id
        and j.customer_id = auth.uid()
        and j.status = 'completed'
        and o.status = 'accepted'
        and o.provider_id = reviews.provider_id
        and pp.profile_id = reviews.reviewee_id
    )
  );

create policy "Provider can review customer for own completed job" on public.reviews
  for insert with check (
    reviewer_id = auth.uid()
    and target_type = 'customer'
    and hidden_at is null
    and exists (
      select 1
      from public.jobs j
      join public.offers o on o.job_id = j.id
      join public.provider_profiles pp on pp.id = o.provider_id
      where j.id = reviews.job_id
        and j.customer_id = reviews.reviewee_id
        and j.status = 'completed'
        and o.status = 'accepted'
        and pp.profile_id = auth.uid()
        and (reviews.provider_id is null or reviews.provider_id = pp.id)
    )
  );

create policy "Admin can moderate reviews" on public.reviews
  for update using (public.is_admin()) with check (public.is_admin());

create policy "Admin can delete reviews" on public.reviews
  for delete using (public.is_admin());
