-- Add soft-delete and edit support to messages table.
-- New columns: edited_at, deleted_at, deleted_by
-- New RPCs: update_chat_message, delete_chat_message

begin;

-- Add soft-delete and edit timestamp columns
alter table public.messages
  add column if not exists edited_at timestamptz,
  add column if not exists deleted_at timestamptz,
  add column if not exists deleted_by uuid references public.profiles(id);

-- Index to quickly find non-deleted messages in a conversation
create index if not exists idx_messages_conversation_active
  on public.messages(conversation_id, created_at)
  where deleted_at is null;

-- RPC: Update a chat message (only the sender, only non-deleted messages)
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

  update messages
  set
    text = p_text,
    edited_at = now()
  where id = p_message_id
  returning * into v_message;

  return v_message;
end;
$$;

-- RPC: Soft-delete a chat message (only the sender)
create or replace function public.delete_chat_message(
  p_message_id uuid
) returns public.messages
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  v_message messages%rowtype;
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

  return v_message;
end;
$$;

grant execute on function public.update_chat_message(uuid, text) to authenticated;
grant execute on function public.delete_chat_message(uuid) to authenticated;

commit;
