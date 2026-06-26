-- Add per-participant conversation hiding.
-- Users can remove a conversation from their own inbox without deleting the
-- other participant's history or the underlying messages.

begin;

alter table public.conversations
  add column if not exists customer_deleted_at timestamptz,
  add column if not exists provider_deleted_at timestamptz;

create index if not exists idx_conversations_customer_visible
  on public.conversations(customer_id, last_message_at desc, created_at desc)
  where customer_deleted_at is null;

create index if not exists idx_conversations_provider_visible
  on public.conversations(provider_id, last_message_at desc, created_at desc)
  where provider_deleted_at is null;

create or replace function public.delete_conversation_for_me(
  p_conversation_id uuid
) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile_id uuid;
  v_conversation public.conversations%rowtype;
  v_provider_profile_id uuid;
begin
  v_profile_id := auth.uid();

  select * into v_conversation
  from public.conversations
  where id = p_conversation_id;

  if not found then
    raise sqlstate 'PT404' using
      message = 'Sohbet bulunamadı.',
      errcode = 'conversation_not_found';
  end if;

  select profile_id into v_provider_profile_id
  from public.provider_profiles
  where id = v_conversation.provider_id;

  if v_conversation.customer_id = v_profile_id then
    update public.conversations
    set customer_deleted_at = now()
    where id = p_conversation_id;
    return;
  end if;

  if v_provider_profile_id = v_profile_id then
    update public.conversations
    set provider_deleted_at = now()
    where id = p_conversation_id;
    return;
  end if;

  raise sqlstate 'PT403' using
    message = 'Bu sohbeti silme yetkiniz yok.',
    errcode = 'not_conversation_participant';
end;
$$;

grant execute on function public.delete_conversation_for_me(uuid)
  to authenticated;

create or replace function public.get_my_conversations(
  p_role text,
  p_profile_id uuid,
  p_from int default 0,
  p_to int default 19
)
returns table(
  id uuid,
  job_id uuid,
  customer_id uuid,
  provider_id uuid,
  other_party_name text,
  other_party_avatar_url text,
  last_message_text text,
  last_message_at timestamptz,
  unread_count bigint,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_auth_uid uuid;
begin
  v_auth_uid := auth.uid();

  if not exists (
    select 1
    from public.profiles profile_check
    where profile_check.id = p_profile_id
      and profile_check.id = v_auth_uid
  ) then
    raise exception 'profile_id does not match authenticated user'
      using errcode = 'P0001';
  end if;

  return query
  select
    c.id,
    c.job_id,
    c.customer_id,
    c.provider_id,
    case
      when p_role = 'customer' then coalesce(provider_profile.full_name, 'Bilinmeyen Kullanıcı')
      else coalesce(customer_profile.full_name, 'Bilinmeyen Kullanıcı')
    end as other_party_name,
    case
      when p_role = 'customer' then provider_profile.avatar_url
      else customer_profile.avatar_url
    end as other_party_avatar_url,
    c.last_message_text,
    c.last_message_at,
    (
      select count(*)
      from public.messages m
      where m.conversation_id = c.id
        and m.is_read = false
        and m.sender_id <> p_profile_id
        and m.deleted_at is null
    ) as unread_count,
    c.created_at
  from public.conversations c
  left join public.profiles customer_profile
    on customer_profile.id = c.customer_id
  left join public.provider_profiles provider
    on provider.id = c.provider_id
  left join public.profiles provider_profile
    on provider_profile.id = provider.profile_id
  where
    (
      p_role = 'customer'
      and c.customer_id = p_profile_id
      and c.customer_deleted_at is null
    )
    or (
      p_role = 'provider'
      and provider.profile_id = p_profile_id
      and c.provider_deleted_at is null
    )
  order by c.last_message_at desc nulls last, c.created_at desc
  offset p_from
  limit p_to - p_from + 1;
end;
$$;

grant execute on function public.get_my_conversations(text, uuid, int, int)
  to authenticated;

create or replace function public.send_chat_message(
  p_conversation_id uuid,
  p_text text default null,
  p_image_url text default null
)
returns json
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile_id uuid;
  v_is_participant boolean;
  v_last_text text;
  v_message record;
begin
  v_profile_id := auth.uid();

  if p_text is null and p_image_url is null then
    raise exception 'Either text or image_url must be provided' using errcode = 'P0001';
  end if;

  select exists (
    select 1
    from public.conversations c
    left join public.provider_profiles pp on pp.id = c.provider_id
    where c.id = p_conversation_id
      and (c.customer_id = v_profile_id or pp.profile_id = v_profile_id)
  ) into v_is_participant;

  if not v_is_participant then
    raise exception 'Not a conversation participant' using errcode = 'P0001';
  end if;

  if p_text is not null and p_text <> '' then
    v_last_text := trim(p_text);
  elsif p_image_url is not null then
    v_last_text := 'Görsel gönderildi';
  else
    v_last_text := null;
  end if;

  insert into public.messages (conversation_id, sender_id, text, image_url)
  values (p_conversation_id, v_profile_id, p_text, p_image_url)
  returning * into v_message;

  update public.conversations
  set last_message_text = v_last_text,
      last_message_at = now(),
      customer_deleted_at = null,
      provider_deleted_at = null
  where id = p_conversation_id;

  return row_to_json(v_message);
end;
$$;

grant execute on function public.send_chat_message(uuid, text, text)
  to authenticated;

commit;
