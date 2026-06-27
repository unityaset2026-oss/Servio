-- Add a job-less conversation upsert RPC for direct messages initiated
-- from a provider's public profile (no job / no offer context).
--
-- Uses the same (customer_id, provider_id) uniqueness as the job-based
-- flow, so both paths converge on a single conversation thread.

begin;

create or replace function public.get_or_create_direct_conversation(
  p_customer_id uuid,
  p_provider_id uuid
)
returns public.conversations
language plpgsql
security definer
set search_path = public
as $$
declare
  v_conversation public.conversations;
begin
  if auth.uid() <> p_customer_id then
    raise sqlstate 'PT403' using
      message = 'Bu sohbeti yalnizca musteri baslatabilir.',
      errcode = 'not_conversation_participant';
  end if;

  if not exists (
    select 1 from public.provider_profiles where id = p_provider_id
  ) then
    raise sqlstate 'PT404' using
      message = 'Hizmet veren profili bulunamadi.',
      errcode = 'provider_not_found';
  end if;

  select * into v_conversation
  from public.conversations
  where customer_id = p_customer_id
    and provider_id = p_provider_id;

  if found then
    update public.conversations
    set customer_deleted_at = null,
        provider_deleted_at = null
    where id = v_conversation.id
    returning * into v_conversation;
    return v_conversation;
  end if;

  insert into public.conversations (customer_id, provider_id)
  values (p_customer_id, p_provider_id)
  returning * into v_conversation;

  return v_conversation;
end;
$$;

grant execute on function public.get_or_create_direct_conversation(uuid, uuid)
  to authenticated;

commit;
