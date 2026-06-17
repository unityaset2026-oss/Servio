-- Add unique constraint on reviews.job_id to prevent duplicate reviews at DB level
alter table public.reviews
  add constraint unique_review_job unique (job_id);

-- Index for ordering by creation date
create index if not exists idx_reviews_created_at_desc
  on public.reviews(created_at desc);

-- Update provider_rating function to handle both INSERT and DELETE
-- TG_OP-aware: uses OLD.provider_id for DELETE, NEW.provider_id for INSERT
create or replace function public.update_provider_rating()
returns trigger as $$
declare
  pid uuid;
begin
  if TG_OP = 'DELETE' then
    pid := old.provider_id;
  else
    pid := new.provider_id;
  end if;

  update public.provider_profiles
  set
    avg_rating = (
      select coalesce(round(avg(rating)::numeric, 2), 0)
      from public.reviews
      where provider_id = pid
    ),
    total_reviews = (
      select count(*) from public.reviews
      where provider_id = pid
    )
  where id = pid;

  return coalesce(new, old);
end;
$$ language plpgsql;

-- Recreate INSERT trigger (was dropped automatically when function was replaced)
-- The old trigger is replaced by re-creating it to ensure it uses the updated function
drop trigger if exists on_review_created on public.reviews;

create trigger on_review_created after insert on public.reviews
  for each row execute function public.update_provider_rating();

-- Add DELETE trigger so avg_rating and total_reviews are updated when a review is deleted
create trigger on_review_deleted after delete on public.reviews
  for each row execute function public.update_provider_rating();
