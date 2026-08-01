-- ============================================================================
-- Harden admin dashboard RPC access
-- ============================================================================

create or replace function public.get_admin_dashboard_aggregates()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_start_of_month timestamptz;
  v_today_start timestamptz;
  result jsonb;
begin
  if not public.is_admin() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  v_start_of_month := date_trunc('month', now());
  v_today_start := date_trunc('day', now());

  select jsonb_build_object(
    'totalUsers', coalesce((select count(*) from public.profiles), 0),
    'pendingProviders', coalesce((
      select count(*) from public.provider_profiles where verification_status = 'pending'
    ), 0),
    'activeJobs', coalesce((
      select count(*) from public.jobs where status in ('pending', 'in_progress')
    ), 0),
    'newUsersThisMonth', coalesce((
      select count(*) from public.profiles where created_at >= v_start_of_month
    ), 0),
    'completedJobsThisMonth', coalesce((
      select count(*) from public.jobs
      where status = 'completed' and created_at >= v_start_of_month
    ), 0),
    'todaySummary', jsonb_build_object(
      'jobsCreated', coalesce((
        select count(*) from public.jobs where created_at >= v_today_start
      ), 0),
      'offersMade', coalesce((
        select count(*) from public.offers where created_at >= v_today_start
      ), 0),
      'appointmentsScheduled', coalesce((
        select count(*) from public.appointments where scheduled_at >= v_today_start
      ), 0)
    ),
    'totalCommission', coalesce((
      select sum(commission_amount) from public.transactions where payment_status = 'paid'
    ), 0),
    'jobBreakdown', (
      select jsonb_build_object(
        'pending', count(*) filter (where status = 'pending'),
        'inProgress', count(*) filter (where status = 'in_progress'),
        'completed', count(*) filter (where status = 'completed'),
        'cancelled', count(*) filter (where status = 'cancelled')
      )
      from public.jobs
    ),
    'categoryDistribution', (
      select coalesce(jsonb_agg(
        jsonb_build_object('name', cat.name, 'count', cat.cnt)
        order by cat.cnt desc
      ) filter (where cat.name is not null), '[]'::jsonb)
      from (
        select c.name, count(*) as cnt
        from public.jobs j
        join public.categories c on c.id = j.category_id
        where j.category_id is not null
        group by c.name
        order by cnt desc
        limit 6
      ) cat
    ),
    'onboardingFunnel', (
      select jsonb_build_object(
        'total', count(*),
        'pending', count(*) filter (where verification_status = 'pending'),
        'needsRevision', count(*) filter (where verification_status = 'needs_revision'),
        'approved', count(*) filter (where verification_status = 'approved'),
        'rejected', count(*) filter (where verification_status = 'rejected')
      )
      from public.provider_profiles
    )
  ) into result;

  return result;
end;
$$;

grant execute on function public.get_admin_dashboard_aggregates()
  to authenticated, service_role;

create or replace function public.get_admin_recent_activity(p_limit int default 10)
returns table(
  id text,
  activity_type text,
  title text,
  detail text,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  return query
  (
    select
      ('job-' || j.id) as id,
      'job_created' as activity_type,
      'Yeni is olusturuldu' as title,
      (coalesce(p.full_name, 'Bilinmiyor') || ' - ' || coalesce(j.title, '')) as detail,
      j.created_at
    from public.jobs j
    left join public.profiles p on p.id = j.customer_id
    where j.created_at is not null
    order by j.created_at desc
    limit p_limit
  )
  union all
  (
    select
      ('offer-' || o.id) as id,
      'offer_created' as activity_type,
      'Yeni teklif verildi' as title,
      (coalesce(prof.full_name, 'Bilinmiyor') || ' - ' || coalesce(job.title, '')) as detail,
      o.created_at
    from public.offers o
    left join public.provider_profiles pp on pp.id = o.provider_id
    left join public.profiles prof on prof.id = pp.profile_id
    left join public.jobs job on job.id = o.job_id
    where o.created_at is not null
    order by o.created_at desc
    limit p_limit
  )
  union all
  (
    select
      ('appt-' || a.id) as id,
      'appointment_scheduled' as activity_type,
      'Randevu planlandi' as title,
      (coalesce(cust.full_name, 'Bilinmiyor') || ' - ' || coalesce(prov.full_name, 'Bilinmiyor')) as detail,
      a.created_at
    from public.appointments a
    left join public.profiles cust on cust.id = a.customer_id
    left join public.provider_profiles pp2 on pp2.id = a.provider_id
    left join public.profiles prov on prov.id = pp2.profile_id
    where a.created_at is not null
    order by a.created_at desc
    limit p_limit
  )
  order by created_at desc
  limit p_limit;
end;
$$;

grant execute on function public.get_admin_recent_activity(int)
  to authenticated, service_role;

