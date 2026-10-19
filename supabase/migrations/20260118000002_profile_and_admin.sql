-- =====================================================================
-- Connect — self-service profile editing + admin account editing
-- Additive only. Safe to run multiple times.
--
-- `profiles` has SELECT granted to `authenticated` but no UPDATE, so all
-- writes go through SECURITY DEFINER functions (same pattern as the rest
-- of the backend).
-- =====================================================================

-- ---------------------------------------------------------------------
-- Any signed-in user can rename themselves.
-- ---------------------------------------------------------------------
create or replace function public.update_my_profile(p_full_name text)
returns public.profiles
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
  v_row public.profiles;
begin
  if public.app_role() is null then
    raise exception 'not allowed';
  end if;

  if p_full_name is null or length(trim(p_full_name)) < 2 then
    raise exception 'invalid_name';
  end if;

  update public.profiles
     set full_name = trim(p_full_name)
   where id = auth.uid()
  returning * into v_row;

  if v_row.id is null then
    raise exception 'profile_not_found';
  end if;

  return v_row;
end
$function$;

-- ---------------------------------------------------------------------
-- An active admin can edit another account's name / role / student number.
-- The login identity (username + auth email) is intentionally untouched.
-- ---------------------------------------------------------------------
create or replace function public.admin_update_user(
  p_user_id        uuid,
  p_full_name      text,
  p_role           text,
  p_student_number text default null
)
returns public.profiles
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
  v_row    public.profiles;
  v_number text;
begin
  perform public.require_role(array['admin']);

  if p_user_id = auth.uid() then
    raise exception 'cannot_edit_self';
  end if;

  if p_role is null or p_role not in ('admin', 'taker', 'student') then
    raise exception 'invalid_role';
  end if;

  if p_full_name is null or length(trim(p_full_name)) < 2 then
    raise exception 'invalid_name';
  end if;

  v_number := nullif(trim(coalesce(p_student_number, '')), '');

  if p_role = 'student' then
    v_number := coalesce(
      v_number,
      (select student_number from public.profiles where id = p_user_id)
    );
    if v_number is null then
      raise exception 'student_number_required';
    end if;
  else
    v_number := null;
  end if;

  update public.profiles
     set full_name      = trim(p_full_name),
         role           = p_role,
         student_number = v_number
   where id = p_user_id
  returning * into v_row;

  if v_row.id is null then
    raise exception 'user_not_found';
  end if;

  return v_row;
end
$function$;

grant execute on function public.update_my_profile(text) to authenticated;
grant execute on function public.admin_update_user(uuid, text, text, text) to authenticated;
