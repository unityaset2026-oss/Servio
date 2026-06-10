-- ═══════════════════════════════════════════════
-- Realtime publication for chat messages
-- ═══════════════════════════════════════════════

-- Add the messages table to the realtime publication so
-- .stream() calls in chat_repository.dart can receive live data.
alter publication supabase_realtime add table public.messages;

-- ═══════════════════════════════════════════════
-- Consolidated customer stats RPC (replaces 3 N+1 count queries)
-- ═══════════════════════════════════════════════

CREATE OR REPLACE FUNCTION public.get_customer_job_stats(customer_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  result jsonb;
BEGIN
  SELECT jsonb_build_object(
    'total', count(*),
    'completed', count(*) FILTER (WHERE status = 'completed'),
    'cancelled', count(*) FILTER (WHERE status = 'cancelled')
  ) INTO result
  FROM public.jobs
  WHERE jobs.customer_id = get_customer_job_stats.customer_id;

  RETURN coalesce(result, '{"total": 0, "completed": 0, "cancelled": 0}'::jsonb);
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_customer_job_stats(uuid) TO authenticated;
