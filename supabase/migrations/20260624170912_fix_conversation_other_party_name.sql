-- Fix: Add COALESCE to other_party_name in get_my_conversations to prevent
-- null cast errors when a participant's profile doesn't exist.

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
    SELECT 1
    FROM public.profiles profile_check
    WHERE profile_check.id = p_profile_id
      AND profile_check.id = v_auth_uid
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
      WHEN p_role = 'customer' THEN COALESCE(p.full_name, 'Bilinmeyen Kullanıcı')
      ELSE COALESCE(cust.full_name, 'Bilinmeyen Kullanıcı')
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

GRANT EXECUTE ON FUNCTION get_my_conversations(text, uuid, int, int) TO authenticated;
