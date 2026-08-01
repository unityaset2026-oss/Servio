-- Add last_seen_at column to profiles for presence detection
alter table public.profiles
  add column if not exists last_seen_at timestamptz;

-- Allow chat participants to read each other's profiles
-- This covers the case where a customer reads a provider's profile
-- (already allowed via "Anyone can view provider profiles") and
-- where a provider reads a customer's profile (not previously allowed).
drop policy if exists "Chat participants can read each other's profiles" on public.profiles;
create policy "Chat participants can read each other's profiles"
  on public.profiles for select
  using (
    exists (
      select 1 from public.conversations
      where (customer_id = auth.uid() and provider_id = profiles.id)
         or (provider_id = auth.uid() and customer_id = profiles.id)
    )
  );

-- Add profiles to realtime publication so last_seen_at changes are broadcast
alter publication supabase_realtime add table public.profiles;

-- Add conversations to realtime publication so conversation list updates
-- in real-time when last_message_text or last_message_at changes.
alter publication supabase_realtime add table public.conversations;
