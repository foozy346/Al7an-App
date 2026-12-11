-- ---------------------------------------------------------------------------
-- Al7an App - Phase 1 auth helpers
-- Profile bootstrap, role checks and role-escalation guards.
-- ---------------------------------------------------------------------------

-- Admins are profiles with role = 'admin'. SECURITY DEFINER is intentional:
-- the function must be able to read profiles without triggering RLS recursion.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select coalesce(
    (
      select p.role = 'admin'::public.account_type
      from public.profiles p
      where p.id = auth.uid()
    ),
    false
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

-- Create a profile automatically whenever an auth user is created.
-- A role may be supplied in app_metadata for trusted provisioning workflows.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  requested_role public.account_type := 'user';
begin
  if coalesce(new.raw_app_meta_data ->> 'role', '') = 'admin' then
    requested_role := 'admin';
  end if;

  -- Allow the trusted bootstrap trigger to create an admin profile while the
  -- role guard below is active.
  perform set_config('al7an.provisioning', 'on', true);

  insert into public.profiles (id, email, full_name, avatar_url, role)
  values (
    new.id,
    new.email,
    nullif(new.raw_user_meta_data ->> 'full_name', ''),
    nullif(new.raw_user_meta_data ->> 'avatar_url', ''),
    requested_role
  )
  on conflict (id) do nothing;

  perform set_config('al7an.provisioning', 'off', true);

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- A normal user must never be able to promote themselves or anyone else.
-- Admins keep full control over roles.
create or replace function public.guard_profile_role()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if tg_op = 'INSERT' then
    if new.role = 'admin'::public.account_type
      and not public.is_admin()
      and coalesce(current_setting('al7an.provisioning', true), 'off') <> 'on'
    then
      raise exception 'only admins can create admin profiles'
        using errcode = '42501';
    end if;
    return new;
  end if;

  if new.role is distinct from old.role
    and not public.is_admin()
    and coalesce(current_setting('al7an.provisioning', true), 'off') <> 'on'
  then
    raise exception 'only admins can change account roles'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists profiles_guard_role_insert on public.profiles;
create trigger profiles_guard_role_insert
  before insert on public.profiles
  for each row execute function public.guard_profile_role();

drop trigger if exists profiles_guard_role_update on public.profiles;
create trigger profiles_guard_role_update
  before update on public.profiles
  for each row execute function public.guard_profile_role();

-- Keep a profile's email in sync if the auth email changes.
create or replace function public.sync_profile_email()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  update public.profiles
  set email = new.email
  where id = new.id;

  return new;
end;
$$;

drop trigger if exists on_auth_user_email_updated on auth.users;
create trigger on_auth_user_email_updated
  after update of email on auth.users
  for each row execute function public.sync_profile_email();
