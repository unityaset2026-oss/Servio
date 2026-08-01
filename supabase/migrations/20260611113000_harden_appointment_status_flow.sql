-- Harden appointment status transitions.
-- Allowed transitions:
-- scheduled -> in_progress: provider only
-- in_progress -> completed: provider only
-- scheduled/in_progress -> cancelled: customer or provider
-- completed/cancelled are terminal states

create or replace function public.update_appointment_status(
  p_appointment_id uuid,
  p_status text
)
returns public.appointments
language plpgsql
security definer
set search_path = public
as $$
declare
  v_appointment public.appointments;
  v_is_customer boolean;
  v_is_provider boolean;
begin
  if p_status not in ('scheduled', 'in_progress', 'completed', 'cancelled') then
    raise exception 'invalid_appointment_status';
  end if;

  select * into v_appointment
  from public.appointments
  where id = p_appointment_id
  for update;

  if not found then
    raise exception 'appointment_not_found';
  end if;

  v_is_customer := v_appointment.customer_id = auth.uid();
  v_is_provider := exists (
    select 1
    from public.provider_profiles
    where id = v_appointment.provider_id
      and profile_id = auth.uid()
  );

  if not v_is_customer and not v_is_provider then
    raise exception 'not_appointment_participant';
  end if;

  if v_appointment.status in ('completed', 'cancelled') then
    raise exception 'appointment_status_terminal';
  end if;

  if p_status = v_appointment.status then
    return v_appointment;
  end if;

  if p_status = 'scheduled' then
    raise exception 'invalid_appointment_status_transition';
  end if;

  if p_status = 'in_progress' then
    if not v_is_provider then
      raise exception 'only_provider_can_start_appointment';
    end if;

    if v_appointment.status <> 'scheduled' then
      raise exception 'invalid_appointment_status_transition';
    end if;
  elsif p_status = 'completed' then
    if not v_is_provider then
      raise exception 'only_provider_can_complete_appointment';
    end if;

    if v_appointment.status <> 'in_progress' then
      raise exception 'invalid_appointment_status_transition';
    end if;
  elsif p_status = 'cancelled' then
    if v_appointment.status not in ('scheduled', 'in_progress') then
      raise exception 'invalid_appointment_status_transition';
    end if;
  end if;

  update public.appointments
  set status = p_status,
      updated_at = now()
  where id = p_appointment_id
  returning * into v_appointment;

  if p_status = 'in_progress' then
    update public.jobs
    set status = 'in_progress',
        updated_at = now()
    where id = v_appointment.job_id;
  elsif p_status = 'completed' then
    update public.jobs
    set status = 'completed',
        updated_at = now()
    where id = v_appointment.job_id;
  elsif p_status = 'cancelled' then
    update public.jobs
    set status = 'accepted',
        updated_at = now()
    where id = v_appointment.job_id
      and status in ('accepted', 'in_progress');
  end if;

  return v_appointment;
end;
$$;

grant execute on function public.update_appointment_status(uuid, text)
  to authenticated;

notify pgrst, 'reload schema';
