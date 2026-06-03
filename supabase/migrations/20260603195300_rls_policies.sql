create or replace function public.is_admin()
returns boolean as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid()
    and role = 'admin'
  );
$$ language sql stable security definer set search_path = public;

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.provider_profiles enable row level security;
alter table public.portfolio_items enable row level security;
alter table public.jobs enable row level security;
alter table public.offers enable row level security;
alter table public.appointments enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.reviews enable row level security;
alter table public.notification_tokens enable row level security;
alter table public.notifications enable row level security;
alter table public.provider_sub_merchants enable row level security;
alter table public.transactions enable row level security;
alter table public.payout_requests enable row level security;
alter table public.refund_requests enable row level security;
alter table public.media_files enable row level security;

create policy "Users can read own profile" on public.profiles
  for select using (auth.uid() = id);

create policy "Users can update own profile" on public.profiles
  for update using (auth.uid() = id);

create policy "Users can insert own profile" on public.profiles
  for insert with check (auth.uid() = id);

create policy "Anyone can view provider profiles" on public.profiles
  for select using (role = 'provider');

create policy "Admin can view all profiles" on public.profiles
  for select using (public.is_admin());

create policy "Anyone can read categories" on public.categories
  for select using (true);

create policy "Admin can insert categories" on public.categories
  for insert with check (public.is_admin());

create policy "Admin can update categories" on public.categories
  for update using (public.is_admin());

create policy "Admin can delete categories" on public.categories
  for delete using (public.is_admin());

create policy "Anyone can read provider profiles" on public.provider_profiles
  for select using (true);

create policy "Provider can insert own profile" on public.provider_profiles
  for insert with check (profile_id = auth.uid());

create policy "Provider can update own profile" on public.provider_profiles
  for update using (profile_id = auth.uid());

create policy "Admin full access provider profiles" on public.provider_profiles
  for all using (public.is_admin()) with check (public.is_admin());

create policy "Anyone can read portfolio" on public.portfolio_items
  for select using (true);

create policy "Provider can insert own portfolio" on public.portfolio_items
  for insert with check (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Provider can update own portfolio" on public.portfolio_items
  for update using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Provider can delete own portfolio" on public.portfolio_items
  for delete using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Customer can read own jobs" on public.jobs
  for select using (customer_id = auth.uid());

create policy "Providers can read relevant jobs" on public.jobs
  for select using (
    exists (
      select 1 from public.provider_profiles pp
      where pp.profile_id = auth.uid()
      and pp.category_id = jobs.category_id
    )
    and status in ('pending', 'offered')
  );

create policy "Customer can insert jobs" on public.jobs
  for insert with check (
    customer_id = auth.uid()
    and exists (
      select 1 from public.profiles
      where id = auth.uid()
      and role = 'customer'
    )
  );

create policy "Customer can update own pending jobs" on public.jobs
  for update using (customer_id = auth.uid() and status = 'pending');

create policy "Admin can view all jobs" on public.jobs
  for select using (public.is_admin());

create policy "Customer can read offers for own jobs" on public.offers
  for select using (
    exists (
      select 1 from public.jobs
      where id = job_id
      and customer_id = auth.uid()
    )
  );

create policy "Provider can read own offers" on public.offers
  for select using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Provider can insert offers" on public.offers
  for insert with check (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Customer can update offer status on own jobs" on public.offers
  for update using (
    exists (
      select 1 from public.jobs
      where id = job_id
      and customer_id = auth.uid()
    )
  );

create policy "Admin can view all offers" on public.offers
  for select using (public.is_admin());

create policy "Customer can read own appointments" on public.appointments
  for select using (customer_id = auth.uid());

create policy "Provider can read own appointments" on public.appointments
  for select using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Both parties can update appointment status" on public.appointments
  for update using (
    customer_id = auth.uid()
    or provider_id in (
      select id from public.provider_profiles
      where profile_id = auth.uid()
    )
  );

create policy "Participants can read own conversations" on public.conversations
  for select using (
    customer_id = auth.uid()
    or provider_id in (
      select id from public.provider_profiles
      where profile_id = auth.uid()
    )
  );

create policy "Participants can create conversations" on public.conversations
  for insert with check (
    customer_id = auth.uid()
    or provider_id in (
      select id from public.provider_profiles
      where profile_id = auth.uid()
    )
  );

create policy "Participants can read messages" on public.messages
  for select using (
    exists (
      select 1 from public.conversations c
      where c.id = conversation_id
      and (
        c.customer_id = auth.uid()
        or c.provider_id in (
          select id from public.provider_profiles
          where profile_id = auth.uid()
        )
      )
    )
  );

create policy "Participants can insert messages" on public.messages
  for insert with check (
    sender_id = auth.uid()
    and exists (
      select 1 from public.conversations c
      where c.id = conversation_id
      and (
        c.customer_id = auth.uid()
        or c.provider_id in (
          select id from public.provider_profiles
          where profile_id = auth.uid()
        )
      )
    )
  );

create policy "Participants can update message read status" on public.messages
  for update using (
    exists (
      select 1 from public.conversations c
      where c.id = conversation_id
      and (
        c.customer_id = auth.uid()
        or c.provider_id in (
          select id from public.provider_profiles
          where profile_id = auth.uid()
        )
      )
    )
  );

create policy "Anyone can read reviews" on public.reviews
  for select using (true);

create policy "Customer can insert review for own completed job" on public.reviews
  for insert with check (
    reviewer_id = auth.uid()
    and exists (
      select 1 from public.jobs
      where id = job_id
      and customer_id = auth.uid()
      and status = 'completed'
    )
  );

create policy "Admin can delete reviews" on public.reviews
  for delete using (public.is_admin());

create policy "Users can manage own tokens" on public.notification_tokens
  for all using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy "Users can read own notifications" on public.notifications
  for select using (profile_id = auth.uid());

create policy "Users can update own notifications" on public.notifications
  for update using (profile_id = auth.uid());

create policy "Provider can read own sub merchant" on public.provider_sub_merchants
  for select using (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "Provider can insert own sub merchant" on public.provider_sub_merchants
  for insert with check (
    exists (
      select 1 from public.provider_profiles
      where id = provider_id
      and profile_id = auth.uid()
    )
  );

create policy "Admin can manage sub merchants" on public.provider_sub_merchants
  for all using (public.is_admin()) with check (public.is_admin());

create policy "Parties can read own transactions" on public.transactions
  for select using (
    customer_id = auth.uid()
    or provider_id in (
      select id from public.provider_profiles
      where profile_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "Provider can read own payout requests" on public.payout_requests
  for select using (
    provider_id in (
      select id from public.provider_profiles
      where profile_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "Provider can insert own payout requests" on public.payout_requests
  for insert with check (
    provider_id in (
      select id from public.provider_profiles
      where profile_id = auth.uid()
    )
  );

create policy "Admin can manage payout requests" on public.payout_requests
  for all using (public.is_admin()) with check (public.is_admin());

create policy "Participants can read own refund requests" on public.refund_requests
  for select using (
    requested_by = auth.uid()
    or transaction_id in (
      select id from public.transactions
      where customer_id = auth.uid()
      or provider_id in (
        select id from public.provider_profiles
        where profile_id = auth.uid()
      )
    )
    or public.is_admin()
  );

create policy "Participants can insert refund requests" on public.refund_requests
  for insert with check (
    requested_by = auth.uid()
    and transaction_id in (
      select id from public.transactions
      where customer_id = auth.uid()
      or provider_id in (
        select id from public.provider_profiles
        where profile_id = auth.uid()
      )
    )
  );

create policy "Admin can manage refund requests" on public.refund_requests
  for all using (public.is_admin()) with check (public.is_admin());

create policy "Users can read own media files" on public.media_files
  for select using (owner_id = auth.uid() or public.is_admin());

create policy "Users can insert own media files" on public.media_files
  for insert with check (owner_id = auth.uid());

create policy "Users can delete own media files" on public.media_files
  for delete using (owner_id = auth.uid() or public.is_admin());
