-- =============================================================================
-- Extended Dashboard Aggregate RPC — all metrics in a single call
-- Replaces 12 separate count queries with one snapshot
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_admin_dashboard_aggregates()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_start_of_month timestamptz;
  v_today_start timestamptz;
  result jsonb;
BEGIN
  v_start_of_month := date_trunc('month', now());
  v_today_start := date_trunc('day', now());

  SELECT jsonb_build_object(
    'totalUsers', COALESCE((SELECT COUNT(*) FROM public.profiles), 0),
    'pendingProviders', COALESCE((
      SELECT COUNT(*) FROM public.provider_profiles WHERE verification_status = 'pending'
    ), 0),
    'activeJobs', COALESCE((
      SELECT COUNT(*) FROM public.jobs WHERE status IN ('pending', 'in_progress')
    ), 0),
    'newUsersThisMonth', COALESCE((
      SELECT COUNT(*) FROM public.profiles WHERE created_at >= v_start_of_month
    ), 0),
    'completedJobsThisMonth', COALESCE((
      SELECT COUNT(*) FROM public.jobs
      WHERE status = 'completed' AND created_at >= v_start_of_month
    ), 0),
    'todaySummary', jsonb_build_object(
      'jobsCreated', COALESCE((
        SELECT COUNT(*) FROM public.jobs WHERE created_at >= v_today_start
      ), 0),
      'offersMade', COALESCE((
        SELECT COUNT(*) FROM public.offers WHERE created_at >= v_today_start
      ), 0),
      'appointmentsScheduled', COALESCE((
        SELECT COUNT(*) FROM public.appointments WHERE scheduled_at >= v_today_start
      ), 0)
    ),
    'totalCommission', COALESCE((
      SELECT SUM(commission_amount) FROM public.transactions WHERE payment_status = 'paid'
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

-- =============================================================================
-- Admin Recent Activity RPC — UNION ALL merge of jobs/offers/appointments
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_admin_recent_activity(p_limit int DEFAULT 10)
RETURNS TABLE(
  id text,
  activity_type text,
  title text,
  detail text,
  created_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  RETURN QUERY
  (
    SELECT
      ('job-' || j.id) AS id,
      'job_created' AS activity_type,
      'Yeni is olusturuldu' AS title,
      (COALESCE(p.full_name, 'Bilinmiyor') || ' — ' || COALESCE(j.title, '')) AS detail,
      j.created_at
    FROM public.jobs j
    LEFT JOIN public.profiles p ON p.id = j.customer_id
    WHERE j.created_at IS NOT NULL
    ORDER BY j.created_at DESC
    LIMIT p_limit
  )
  UNION ALL
  (
    SELECT
      ('offer-' || o.id) AS id,
      'offer_created' AS activity_type,
      'Yeni teklif verildi' AS title,
      (COALESCE(prof.full_name, 'Bilinmiyor') || ' — ' || COALESCE(job.title, '')) AS detail,
      o.created_at
    FROM public.offers o
    LEFT JOIN public.provider_profiles pp ON pp.id = o.provider_id
    LEFT JOIN public.profiles prof ON prof.id = pp.profile_id
    LEFT JOIN public.jobs job ON job.id = o.job_id
    WHERE o.created_at IS NOT NULL
    ORDER BY o.created_at DESC
    LIMIT p_limit
  )
  UNION ALL
  (
    SELECT
      ('appt-' || a.id) AS id,
      'appointment_scheduled' AS activity_type,
      'Randevu planlandi' AS title,
      (COALESCE(cust.full_name, 'Bilinmiyor') || ' ↔ ' || COALESCE(prov.full_name, 'Bilinmiyor')) AS detail,
      a.created_at
    FROM public.appointments a
    LEFT JOIN public.profiles cust ON cust.id = a.customer_id
    LEFT JOIN public.provider_profiles pp2 ON pp2.id = a.provider_id
    LEFT JOIN public.profiles prov ON prov.id = pp2.profile_id
    WHERE a.created_at IS NOT NULL
    ORDER BY a.created_at DESC
    LIMIT p_limit
  )
  ORDER BY created_at DESC
  LIMIT p_limit;
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_admin_recent_activity(int) TO authenticated, service_role;
