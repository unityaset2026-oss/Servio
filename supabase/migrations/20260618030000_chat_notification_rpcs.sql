-- =============================================================================
-- Chat & Notification RPCs for Phase 5 Hardening
-- =============================================================================

-- ---------------------------------------------------------------------------
-- get_my_conversations: Returns conversation list with participant info,
-- last message, and unread count for the current user.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION get_my_conversations(
  p_role text,
  p_profile_id uuid,
  p_from int DEFAULT 0,
  p_to int DEFAULT 19
)
RETURNS TABLE(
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
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_auth_uid uuid;
BEGIN
  v_auth_uid := auth.uid();

  -- Verify the profile_id belongs to the authenticated user
  IF NOT EXISTS (
    SELECT 1 FROM public.profiles WHERE id = p_profile_id AND id = v_auth_uid
  ) THEN
    RAISE EXCEPTION 'profile_id does not match authenticated user'
      USING ERRCODE = 'P0001';
  END IF;

  RETURN QUERY
  SELECT
    c.id,
    c.job_id,
    c.customer_id,
    c.provider_id,
    CASE
      WHEN p_role = 'customer' THEN p.full_name
      ELSE cust.full_name
    END AS other_party_name,
    CASE
      WHEN p_role = 'customer' THEN p.avatar_url
      ELSE cust.avatar_url
    END AS other_party_avatar_url,
    c.last_message_text,
    c.last_message_at,
    (
      SELECT COUNT(*)
      FROM public.messages m
      WHERE m.conversation_id = c.id
        AND m.is_read = false
        AND m.sender_id <> p_profile_id
    ) AS unread_count,
    c.created_at
  FROM public.conversations c
  LEFT JOIN public.profiles cust ON cust.id = c.customer_id
  LEFT JOIN public.provider_profiles pp ON pp.id = c.provider_id
  LEFT JOIN public.profiles p ON p.id = pp.profile_id
  WHERE
    (p_role = 'customer' AND c.customer_id = p_profile_id)
    OR (p_role = 'provider' AND pp.profile_id = p_profile_id)
  ORDER BY c.last_message_at DESC NULLS LAST, c.created_at DESC
  OFFSET p_from
  LIMIT p_to - p_from + 1;
END;
$$;

-- ---------------------------------------------------------------------------
-- mark_conversation_read: Marks all messages from other senders as read
-- in a conversation. Only works for conversation participants.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION mark_conversation_read(p_conversation_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_profile_id uuid;
  v_is_participant boolean;
BEGIN
  v_profile_id := auth.uid();

  SELECT EXISTS (
    SELECT 1 FROM public.conversations c
    LEFT JOIN public.provider_profiles pp ON pp.id = c.provider_id
    WHERE c.id = p_conversation_id
      AND (c.customer_id = v_profile_id OR pp.profile_id = v_profile_id)
  ) INTO v_is_participant;

  IF NOT v_is_participant THEN
    RAISE EXCEPTION 'Not a conversation participant' USING ERRCODE = 'P0001';
  END IF;

  UPDATE public.messages
  SET is_read = true
  WHERE conversation_id = p_conversation_id
    AND sender_id <> v_profile_id
    AND is_read = false;
END;
$$;

-- ---------------------------------------------------------------------------
-- send_chat_message: Sends a message with transactional conversation update.
-- Validates: actor is participant, text or image_url provided.
-- Updates: conversations.last_message_text, conversations.last_message_at.
-- Returns: the created message row as json.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION send_chat_message(
  p_conversation_id uuid,
  p_text text DEFAULT NULL,
  p_image_url text DEFAULT NULL
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_profile_id uuid;
  v_is_participant boolean;
  v_last_text text;
  v_message record;
BEGIN
  v_profile_id := auth.uid();

  -- Validate at least text or image_url
  IF p_text IS NULL AND p_image_url IS NULL THEN
    RAISE EXCEPTION 'Either text or image_url must be provided' USING ERRCODE = 'P0001';
  END IF;

  -- Validate participant
  SELECT EXISTS (
    SELECT 1 FROM public.conversations c
    LEFT JOIN public.provider_profiles pp ON pp.id = c.provider_id
    WHERE c.id = p_conversation_id
      AND (c.customer_id = v_profile_id OR pp.profile_id = v_profile_id)
  ) INTO v_is_participant;

  IF NOT v_is_participant THEN
    RAISE EXCEPTION 'Not a conversation participant' USING ERRCODE = 'P0001';
  END IF;

  -- Compute last_message_text
  IF p_text IS NOT NULL AND p_text <> '' THEN
    v_last_text := trim(p_text);
  ELSIF p_image_url IS NOT NULL THEN
    v_last_text := 'Görsel gönderildi';
  ELSE
    v_last_text := NULL;
  END IF;

  -- Insert message
  INSERT INTO public.messages (conversation_id, sender_id, text, image_url)
  VALUES (p_conversation_id, v_profile_id, p_text, p_image_url)
  RETURNING * INTO v_message;

  -- Update conversation
  UPDATE public.conversations
  SET last_message_text = v_last_text,
      last_message_at = NOW()
  WHERE id = p_conversation_id;

  RETURN row_to_json(v_message);
END;
$$;

-- ---------------------------------------------------------------------------
-- get_profile_id_for_provider: Resolves provider_profiles.id to profiles.id.
-- Used by notification dispatch to ensure correct FK reference.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION get_profile_id_for_provider(p_provider_id uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_profile_id uuid;
BEGIN
  SELECT profile_id INTO v_profile_id
  FROM public.provider_profiles
  WHERE id = p_provider_id;

  RETURN v_profile_id;
END;
$$;

-- ---------------------------------------------------------------------------
-- Grant execute permissions
-- ---------------------------------------------------------------------------
GRANT EXECUTE ON FUNCTION get_my_conversations(text, uuid, int, int) TO authenticated;
GRANT EXECUTE ON FUNCTION mark_conversation_read(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION send_chat_message(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION get_profile_id_for_provider(uuid) TO authenticated;
