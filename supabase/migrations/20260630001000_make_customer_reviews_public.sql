drop policy if exists "Related users can read visible customer reviews" on public.reviews;
drop policy if exists "Anyone can read visible customer reviews" on public.reviews;

create policy "Anyone can read visible customer reviews" on public.reviews
  for select using (
    target_type = 'customer'
    and hidden_at is null
  );
