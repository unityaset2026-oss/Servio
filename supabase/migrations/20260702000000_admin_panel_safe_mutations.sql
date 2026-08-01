-- ============================================================================
-- Admin panel safe mutation RPCs
-- ============================================================================

create table if not exists public.admin_audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_profile_id uuid references public.profiles(id) on delete set null,
  action text not null,
  target_type text not null,
  target_id uuid,
  target_label text,
  note text,
  before_state jsonb,
  after_state jsonb,
  created_at timestamptz default now()
);

alter table public.admin_audit_logs enable row level security;

drop policy if exists "Admins can read audit logs" on public.admin_audit_logs;
create policy "Admins can read audit logs"
  on public.admin_audit_logs
  for select
  using (public.is_admin());

drop policy if exists "Admins can insert audit logs" on public.admin_audit_logs;
create policy "Admins can insert audit logs"
  on public.admin_audit_logs
  for insert
  with check (public.is_admin());

create index if not exists idx_admin_audit_logs_created_at
  on public.admin_audit_logs(created_at desc);
create index if not exists idx_admin_audit_logs_actor
  on public.admin_audit_logs(actor_profile_id);
create index if not exists idx_admin_audit_logs_target
  on public.admin_audit_logs(target_type, target_id);

create or replace function public.admin_record_audit_log(
  p_actor_profile_id uuid,
  p_action text,
  p_target_type text,
  p_target_id uuid default null,
  p_target_label text default null,
  p_note text default null,
  p_before_state jsonb default null,
  p_after_state jsonb default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if not public.is_admin() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  if p_action is null or trim(p_action) = '' then
    raise exception 'Action is required'
      using errcode = 'PT400';
  end if;

  if p_target_type is null or trim(p_target_type) = '' then
    raise exception 'Target type is required'
      using errcode = 'PT400';
  end if;

  insert into public.admin_audit_logs (
    actor_profile_id,
    action,
    target_type,
    target_id,
    target_label,
    note,
    before_state,
    after_state
  )
  values (
    p_actor_profile_id,
    p_action,
    p_target_type,
    p_target_id,
    p_target_label,
    nullif(trim(coalesce(p_note, '')), ''),
    p_before_state,
    p_after_state
  )
  returning id into v_id;

  return v_id;
end;
$$;

create or replace function public.admin_set_job_status(
  p_job_id uuid,
  p_status text,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_current_status text;
begin
  if not public.is_admin() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  if p_status not in ('completed', 'cancelled') then
    raise exception 'Unsupported admin job status'
      using errcode = 'PT400';
  end if;

  if p_admin_note is null or trim(p_admin_note) = '' then
    raise exception 'Admin note is required'
      using errcode = 'PT400';
  end if;

  select status into v_current_status
  from public.jobs
  where id = p_job_id
  for update;

  if not found then
    raise exception 'Job not found'
      using errcode = 'PT404';
  end if;

  if v_current_status in ('completed', 'cancelled') then
    raise exception 'Job is already finalized'
      using errcode = 'PT409';
  end if;

  if p_status = 'completed' and v_current_status not in ('pending', 'offered', 'accepted', 'in_progress') then
    raise exception 'Job cannot be completed from current status'
      using errcode = 'PT409';
  end if;

  if p_status = 'cancelled' and v_current_status not in ('pending', 'offered', 'accepted', 'in_progress') then
    raise exception 'Job cannot be cancelled from current status'
      using errcode = 'PT409';
  end if;

  update public.jobs
  set status = p_status,
      updated_at = now()
  where id = p_job_id;

  if p_status = 'completed' then
    update public.appointments
    set status = 'completed',
        updated_at = now()
    where job_id = p_job_id
      and status in ('scheduled', 'in_progress');
  elsif p_status = 'cancelled' then
    update public.appointments
    set status = 'cancelled',
        updated_at = now()
    where job_id = p_job_id
      and status in ('scheduled', 'in_progress');

    update public.offers
    set status = 'cancelled',
        updated_at = now()
    where job_id = p_job_id
      and status = 'pending';
  end if;

  return jsonb_build_object(
    'success', true,
    'job_id', p_job_id,
    'previous_status', v_current_status,
    'status', p_status,
    'admin_note', p_admin_note
  );
end;
$$;

create or replace function public.admin_set_user_status(
  p_profile_id uuid,
  p_is_active boolean,
  p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_previous_status boolean;
begin
  if not public.is_admin() then
    raise exception 'Admin access required'
      using errcode = 'PT403';
  end if;

  if p_admin_note is null or trim(p_admin_note) = '' then
    raise exception 'Admin note is required'
      using errcode = 'PT400';
  end if;

  select is_active into v_previous_status
  from public.profiles
  where id = p_profile_id
  for update;

  if not found then
    raise exception 'Profile not found'
      using errcode = 'PT404';
  end if;

  update public.profiles
  set is_active = p_is_active,
      updated_at = now()
  where id = p_profile_id;

  return jsonb_build_object(
    'success', true,
    'profile_id', p_profile_id,
    'previous_is_active', v_previous_status,
    'is_active', p_is_active,
    'admin_note', p_admin_note
  );
end;
$$;

grant execute on function public.admin_set_job_status(uuid, text, text)
  to authenticated, service_role;
grant execute on function public.admin_set_user_status(uuid, boolean, text)
  to authenticated, service_role;
grant execute on function public.admin_record_audit_log(uuid, text, text, uuid, text, text, jsonb, jsonb)
  to authenticated, service_role;
