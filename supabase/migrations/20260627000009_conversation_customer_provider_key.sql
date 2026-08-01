-- Change conversation identity key from (job_id, provider_id) to
-- (customer_id, provider_id) so the same customer+provider pair always
-- share a single conversation thread regardless of the job.
--
-- Before: idx_conversations_unique_job_provider on (job_id, provider_id)
-- After:  idx_conversations_unique_customer_provider on (customer_id, provider_id)

begin;

-- ---------------------------------------------------------------------------
-- 1. Deduplicate existing conversations
--    For each (customer_id, provider_id) pair with multiple conversations,
--    keep the most recently active one, move its messages, and delete the rest.
-- ---------------------------------------------------------------------------
do $$
declare
  rec record;
  keep_id uuid;
begin
  for rec in (
    select
      customer_id,
      provider_id,
      array_agg(id order by coalesce(last_message_at, created_at) desc) as conv_ids
    from public.conversations
    group by customer_id, provider_id
    having count(*) > 1
  ) loop
    keep_id := rec.conv_ids[1];

    update public.messages
    set conversation_id = keep_id
    where conversation_id = any(rec.conv_ids[2:]);

    delete from public.conversations
    where id = any(rec.conv_ids[2:]);
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. Replace the unique index
-- ---------------------------------------------------------------------------
drop index if exists idx_conversations_unique_job_provider;

create unique index idx_conversations_unique_customer_provider
  on public.conversations(customer_id, provider_id);

-- ---------------------------------------------------------------------------
-- 3. Update get_or_create_conversation_for_job RPC
--    Now looks up by (customer_id, provider_id) instead of (job_id, provider_id).
--    Updates job_id to reflect the latest job context on existing threads.
-- ---------------------------------------------------------------------------
create or replace function public.get_or_create_conversation_for_job(
  p_job_id uuid,
  p_provider_id uuid
)
returns public.conversations
language plpgsql
security definer
set search_path = public
as $$
declare
  v_job public.jobs;
  v_conversation public.conversations;
begin
  select * into v_job
  from public.jobs
  where id = p_job_id;

  if not found then
    raise exception 'job_not_found';
  end if;

  if v_job.customer_id <> auth.uid()
    and not exists (
      select 1 from public.provider_profiles
      where id = p_provider_id
        and profile_id = auth.uid()
    )
  then
    raise exception 'not_conversation_participant';
  end if;

  if not exists (
    select 1 from public.offers
    where job_id = p_job_id
      and provider_id = p_provider_id
      and status = 'accepted'
  ) then
    raise exception 'accepted_offer_required';
  end if;

  -- Look up by customer + provider (not job + provider)
  select * into v_conversation
  from public.conversations
  where customer_id = v_job.customer_id
    and provider_id = p_provider_id;

  if found then
    update public.conversations
    set job_id = p_job_id
    where id = v_conversation.id
    returning * into v_conversation;
    return v_conversation;
  end if;

  insert into public.conversations (
    job_id,
    customer_id,
    provider_id
  )
  values (
    p_job_id,
    v_job.customer_id,
    p_provider_id
  )
  returning * into v_conversation;

  return v_conversation;
end;
$$;

grant execute on function public.get_or_create_conversation_for_job(uuid, uuid)
  to authenticated;

commit;
