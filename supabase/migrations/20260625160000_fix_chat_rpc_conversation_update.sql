-- Update chat message RPCs to also update conversation summary
-- (last_message_text / last_message_at) when the last message is
-- edited or deleted. This keeps the conversation list consistent.

begin;

-- Recreate update_chat_message with conversation summary update
create or replace function public.update_chat_message(
  p_message_id uuid,
  p_text text
) returns public.messages
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  v_message messages%rowtype;
  v_is_last boolean;
begin
  if p_text is null or btrim(p_text) = '' then
    raise sqlstate 'PT400' using
      message = 'Mesaj boş olamaz.',
      errcode = 'message_empty';
  end if;

  select * into v_message
  from messages
  where id = p_message_id
  for update;

  if not found then
    raise sqlstate 'PT404' using
      message = 'Mesaj bulunamadı.',
      errcode = 'message_not_found';
  end if;

  if v_message.sender_id != auth.uid() then
    raise sqlstate 'PT403' using
      message = 'Sadece kendi mesajlarınızı düzenleyebilirsiniz.',
      errcode = 'not_message_sender';
  end if;

  if v_message.deleted_at is not null then
    raise sqlstate 'PT400' using
      message = 'Silinmiş mesaj düzenlenemez.',
      errcode = 'message_deleted';
  end if;

  -- Check if this is the most recent non-deleted message
  select exists(
    select 1 from messages
    where conversation_id = v_message.conversation_id
      and deleted_at is null
      and id != p_message_id
      and created_at >= v_message.created_at
  ) into v_is_last;

  update messages
  set
    text = p_text,
    edited_at = now()
  where id = p_message_id
  returning * into v_message;

  -- Update conversation summary if this was the last message
  if not v_is_last then
    update conversations
    set last_message_text = p_text
    where id = v_message.conversation_id;
  end if;

  return v_message;
end;
$$;

-- Recreate delete_chat_message with conversation summary update
create or replace function public.delete_chat_message(
  p_message_id uuid
) returns public.messages
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  v_message messages%rowtype;
  v_prev_message messages%rowtype;
begin
  select * into v_message
  from messages
  where id = p_message_id
  for update;

  if not found then
    raise sqlstate 'PT404' using
      message = 'Mesaj bulunamadı.',
      errcode = 'message_not_found';
  end if;

  if v_message.sender_id != auth.uid() then
    raise sqlstate 'PT403' using
      message = 'Sadece kendi mesajlarınızı silebilirsiniz.',
      errcode = 'not_message_sender';
  end if;

  if v_message.deleted_at is not null then
    raise sqlstate 'PT400' using
      message = 'Bu mesaj zaten silinmiş.',
      errcode = 'message_already_deleted';
  end if;

  update messages
  set
    deleted_at = now(),
    deleted_by = auth.uid()
  where id = p_message_id
  returning * into v_message;

  -- If the deleted message was the last active one, update the
  -- conversation summary with the previous non-deleted message.
  select * into v_prev_message
  from messages
  where conversation_id = v_message.conversation_id
    and deleted_at is null
    and id != p_message_id
  order by created_at desc
  limit 1;

  if found then
    update conversations
    set
      last_message_text = coalesce(v_prev_message.text, v_prev_message.image_url, '[silindi]'),
      last_message_at = v_prev_message.created_at
    where id = v_message.conversation_id;
  else
    -- No active messages left in the conversation
    update conversations
    set
      last_message_text = null,
      last_message_at = null
    where id = v_message.conversation_id;
  end if;

  return v_message;
end;
$$;

grant execute on function public.update_chat_message(uuid, text) to authenticated;
grant execute on function public.delete_chat_message(uuid) to authenticated;

commit;
