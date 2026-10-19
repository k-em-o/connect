-- =====================================================================
-- Connect — session name / details / taker name
-- Purely additive: adds three optional columns and lets the taker label
-- today's session. Safe to run multiple times.
-- =====================================================================

alter table public.sessions
  add column if not exists title      text,
  add column if not exists details    text,
  add column if not exists taker_name text;

-- ---------------------------------------------------------------------
-- start_session: now records the taker's chosen name/details/taker name.
-- The single-session-per-day model is kept: re-opening today's session
-- updates the metadata (blank values keep whatever was already stored).
--
-- The old zero-argument overload is dropped: keeping it alongside the new
-- signature makes `rpc('start_session')` ambiguous for PostgREST.
-- ---------------------------------------------------------------------
drop function if exists public.start_session();

create or replace function public.start_session(
  p_title      text default null,
  p_details    text default null,
  p_taker_name text default null
)
returns public.sessions
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
  v_row public.sessions;
begin
  perform public.require_role(array['taker']);

  insert into public.sessions
    (session_date, status, start_time, created_by, title, details, taker_name)
  values
    (public.today_local(),
     'open',
     now(),
     auth.uid(),
     coalesce(nullif(trim(coalesce(p_title, '')), ''), 'Attendance Session'),
     nullif(trim(coalesce(p_details, '')), ''),
     nullif(trim(coalesce(p_taker_name, '')), ''))
  on conflict (session_date) do update
     set status     = 'open',
         end_time   = null,
         title      = coalesce(nullif(trim(coalesce(p_title, '')), ''),
                               public.sessions.title),
         details    = coalesce(nullif(trim(coalesce(p_details, '')), ''),
                               public.sessions.details),
         taker_name = coalesce(nullif(trim(coalesce(p_taker_name, '')), ''),
                               public.sessions.taker_name)
  returning * into v_row;

  return v_row;
end
$function$;

-- ---------------------------------------------------------------------
-- get_today_stats: expose the session metadata so the screens can show it
-- without a second round-trip.
-- ---------------------------------------------------------------------
create or replace function public.get_today_stats()
returns json
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
  v_session public.sessions;
  v_total   int;
  v_present int := 0;
begin
  perform public.require_role(array['admin', 'taker']);

  select * into v_session
    from public.sessions
   where session_date = public.today_local();

  select count(*) into v_total
    from public.profiles
   where role = 'student' and is_active;

  if v_session.id is not null then
    select count(*) into v_present
      from public.attendance_records
     where session_id = v_session.id;
  end if;

  return json_build_object(
    'session_id',     v_session.id,
    'status',         coalesce(v_session.status, 'none'),
    'total_students', v_total,
    'present',        v_present,
    'absent',         greatest(v_total - v_present, 0),
    'title',          v_session.title,
    'details',        v_session.details,
    'taker_name',     v_session.taker_name,
    'session_date',   v_session.session_date,
    'start_time',     v_session.start_time,
    'end_time',       v_session.end_time
  );
end
$function$;
