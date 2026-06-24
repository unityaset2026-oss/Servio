-- =============================================================================
-- Message notification trigger for local development / CI
-- =============================================================================
-- Wires send-message-notification edge function to public.messages INSERT.
--
-- DEFAULT: DISABLED (production-safe). The trigger function checks
--   app.message_notification_enabled before making any HTTP call.
--   Without this GUC set, the trigger returns immediately as a no-op.
--
-- LOCAL ENABLE:
--   ALTER DATABASE postgres SET app.message_notification_enabled = 'true';
--
-- Production: Use Supabase Dashboard → Database Webhooks instead.
--   This migration is safe to push — the trigger is a no-op by default
--   and the exception handler ensures INSERT is never blocked.
--
-- URL override (optional — default is kong:8000):
--   ALTER DATABASE postgres SET app.message_notification_url =
--     'http://host.docker.internal:54321/functions/v1/send-message-notification';
-- =============================================================================

-- Enable pg_net extension for async HTTP calls (no-op if unavailable)
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

-- Trigger function: calls the edge function on every message INSERT
-- only when app.message_notification_enabled = 'true'.
CREATE OR REPLACE FUNCTION public.handle_message_notification()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_fn_url text;
BEGIN
  -- Guard: skip entirely unless explicitly enabled (production-safe)
  IF COALESCE(current_setting('app.message_notification_enabled', true), 'false') <> 'true' THEN
    RETURN NEW;
  END IF;

  v_fn_url := COALESCE(
    current_setting('app.message_notification_url', true),
    'http://kong:8000/functions/v1/send-message-notification'
  );

  PERFORM net.http_post(
    url := v_fn_url,
    headers := jsonb_build_object('Content-Type', 'application/json'),
    body := jsonb_build_object(
      'type', 'INSERT',
      'table', 'messages',
      'schema', 'public',
      'record', row_to_json(NEW)::jsonb,
      'old_record', null
    ),
    timeout_milliseconds := 5000
  );

  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    -- pg_net unavailable or network error — silently continue.
    RETURN NEW;
END;
$$;

-- Trigger: fires AFTER INSERT on public.messages (no-op unless enabled)
DROP TRIGGER IF EXISTS on_message_insert_notification ON public.messages;
CREATE TRIGGER on_message_insert_notification
  AFTER INSERT ON public.messages
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_message_notification();
