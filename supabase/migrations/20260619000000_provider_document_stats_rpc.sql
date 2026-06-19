-- =============================================================================
-- Provider Document Stats RPC — replaces O(n*m) JS-side filtering
-- =============================================================================

CREATE OR REPLACE FUNCTION public.get_provider_document_stats(p_provider_ids uuid[])
RETURNS TABLE(
  provider_id uuid,
  completion_rate int,
  missing_documents int,
  approved_count int
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_total_types int;
BEGIN
  SELECT COUNT(*) INTO v_total_types
  FROM public.provider_document_types
  WHERE is_active = true;

  RETURN QUERY
  SELECT
    ids.pid AS provider_id,
    CASE
      WHEN v_total_types = 0 THEN 100
      ELSE ROUND(COALESCE(sub.approved, 0)::numeric / v_total_types::numeric * 100)
    END::int AS completion_rate,
    GREATEST(v_total_types - COALESCE(sub.approved, 0), 0) AS missing_documents,
    COALESCE(sub.approved, 0) AS approved_count
  FROM unnest(p_provider_ids) AS ids(pid)
  LEFT JOIN LATERAL (
    SELECT COUNT(*)::int AS approved
    FROM public.provider_documents pd
    WHERE pd.provider_id = ids.pid
      AND pd.status = 'approved'
  ) sub ON true;
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_provider_document_stats(uuid[]) TO authenticated, service_role;
