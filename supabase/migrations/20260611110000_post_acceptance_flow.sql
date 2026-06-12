-- Post-Offer Acceptance Flow RPCs

-- 1. Appointment Oluşturma RPC
create or replace function public.create_appointment_for_offer(
  p_offer_id uuid,
  p_scheduled_at timestamptz,
  p_address text default null,
  p_note text default null
)
returns public.appointments
language plpgsql
security definer
set search_path = public
as $$
declare
  v_offer public.offers;
  v_job public.jobs;
  v_appointment public.appointments;
begin
  -- Fetch offer and lock for update
  select * into v_offer
  from public.offers
  where id = p_offer_id
  for update;

  if not found then
    raise exception 'offer_not_found';
  end if;

  if v_offer.status <> 'accepted' then
    raise exception 'offer_not_accepted';
  end if;

  -- Fetch job and lock for update
  select * into v_job
  from public.jobs
  where id = v_offer.job_id
  for update;

  if not found then
    raise exception 'job_not_found';
  end if;

  -- Check if job owner is the one calling
  if v_job.customer_id <> auth.uid() then
    raise exception 'not_job_owner';
  end if;

  -- Job must be in accepted status
  if v_job.status <> 'accepted' then
    raise exception 'job_not_ready_for_appointment';
  end if;

  -- Scheduled time must be in the future
  if p_scheduled_at <= now() then
    raise exception 'appointment_must_be_future';
  end if;

  -- Check for existing active appointments
  if exists (
    select 1 from public.appointments
    where job_id = v_job.id
      and status in ('scheduled', 'in_progress')
  ) then
    raise exception 'active_appointment_exists';
  end if;

  -- Create appointment
  insert into public.appointments (
    job_id,
    offer_id,
    customer_id,
    provider_id,
    scheduled_at,
    address,
    note
  )
  values (
    v_job.id,
    v_offer.id,
    v_job.customer_id,
    v_offer.provider_id,
    p_scheduled_at,
    nullif(btrim(p_address), ''),
    nullif(btrim(p_note), '')
  )
  returning * into v_appointment;

  return v_appointment;
end;
$$;

grant execute on function public.create_appointment_for_offer(uuid, timestamptz, text, text)
  to authenticated;

-- 2. Appointment Status Update RPC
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
begin
  select * into v_appointment
  from public.appointments
  where id = p_appointment_id
  for update;

  if not found then
    raise exception 'appointment_not_found';
  end if;

  -- Authorization checks
  if p_status = 'in_progress' or p_status = 'completed' then
    -- Only provider can start or complete
    if v_appointment.provider_id not in (select id from public.provider_profiles where profile_id = auth.uid()) then
      raise exception 'only_provider_can_update_this_status';
    end if;
  elsif p_status = 'cancelled' then
    -- Both parties can cancel
    if v_appointment.customer_id <> auth.uid() and 
       v_appointment.provider_id not in (select id from public.provider_profiles where profile_id = auth.uid()) then
      raise exception 'not_authorized_to_cancel';
    end if;
  end if;

  -- Update appointment status
  update public.appointments
  set status = p_status,
      updated_at = now()
  where id = p_appointment_id
  returning * into v_appointment;

  -- Sync job status
  if p_status = 'in_progress' then
    update public.jobs set status = 'in_progress' where id = v_appointment.job_id;
  elsif p_status = 'completed' then
    update public.jobs set status = 'completed' where id = v_appointment.job_id;
  elsif p_status = 'cancelled' then
    -- Optionally revert job to accepted or pending based on business rules
    -- For now, let's keep it simple and just update appointment
    null;
  end if;

  return v_appointment;
end;
$$;

grant execute on function public.update_appointment_status(uuid, text)
  to authenticated;

-- 3. Conversation Get Or Create RPC
create unique index if not exists idx_conversations_unique_job_provider
  on public.conversations(job_id, provider_id)
  where job_id is not null;

create or replace function public.get_or_create_conversation_for_job(
  p_job_id uuid,
  p_provider_id uuid
)
returns public.conversations
language plpgsql
security definer
set search_path = public
as $$
declare
  v_job public.jobs;
  v_conversation public.conversations;
begin
  -- Fetch job
  select * into v_job
  from public.jobs
  where id = p_job_id;

  if not found then
    raise exception 'job_not_found';
  end if;

  -- Check participation authorization
  if v_job.customer_id <> auth.uid()
    and not exists (
      select 1 from public.provider_profiles
      where id = p_provider_id
        and profile_id = auth.uid()
    )
  then
    raise exception 'not_conversation_participant';
  end if;

  -- Ensure accepted offer exists between them
  if not exists (
    select 1 from public.offers
    where job_id = p_job_id
      and provider_id = p_provider_id
      and status = 'accepted'
  ) then
    raise exception 'accepted_offer_required';
  end if;

  -- Check existing conversation
  select * into v_conversation
  from public.conversations
  where job_id = p_job_id
    and provider_id = p_provider_id;

  if found then
    return v_conversation;
  end if;

  -- Create new conversation
  insert into public.conversations (
    job_id,
    customer_id,
    provider_id
  )
  values (
    p_job_id,
    v_job.customer_id,
    p_provider_id
  )
  returning * into v_conversation;

  return v_conversation;
end;
$$;

grant execute on function public.get_or_create_conversation_for_job(uuid, uuid)
  to authenticated;

grant select on public.transactions
  to authenticated;

notify pgrst, 'reload schema';
