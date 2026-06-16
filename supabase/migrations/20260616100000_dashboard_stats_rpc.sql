-- ═══════════════════════════════════════════════
-- Admin Dashboard aggregate RPC (replaces client-side aggregation)
-- ═══════════════════════════════════════════════

CREATE OR REPLACE FUNCTION public.get_admin_dashboard_aggregates()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  result jsonb;
BEGIN
  SELECT jsonb_build_object(
    'totalCommission', COALESCE((
      SELECT SUM(commission_amount)
      FROM public.transactions
      WHERE payment_status = 'paid'
    ), 0),
    'jobBreakdown', (
      SELECT jsonb_build_object(
        'pending',   COUNT(*) FILTER (WHERE status = 'pending'),
        'inProgress', COUNT(*) FILTER (WHERE status = 'in_progress'),
        'completed',  COUNT(*) FILTER (WHERE status = 'completed'),
        'cancelled',  COUNT(*) FILTER (WHERE status = 'cancelled')
      )
      FROM public.jobs
    ),
    'categoryDistribution', (
      SELECT COALESCE(jsonb_agg(
        jsonb_build_object('name', cat.name, 'count', cat.cnt)
        ORDER BY cat.cnt DESC
      ) FILTER (WHERE cat.name IS NOT NULL), '[]'::jsonb)
      FROM (
        SELECT c.name, COUNT(*) AS cnt
        FROM public.jobs j
        JOIN public.categories c ON c.id = j.category_id
        WHERE j.category_id IS NOT NULL
        GROUP BY c.name
        ORDER BY cnt DESC
        LIMIT 6
      ) cat
    ),
    'onboardingFunnel', (
      SELECT jsonb_build_object(
        'total',          COUNT(*),
        'pending',        COUNT(*) FILTER (WHERE verification_status = 'pending'),
        'needsRevision',  COUNT(*) FILTER (WHERE verification_status = 'needs_revision'),
        'approved',       COUNT(*) FILTER (WHERE verification_status = 'approved'),
        'rejected',       COUNT(*) FILTER (WHERE verification_status = 'rejected')
      )
      FROM public.provider_profiles
    )
  ) INTO result;

  RETURN result;
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_admin_dashboard_aggregates() TO authenticated, service_role;
