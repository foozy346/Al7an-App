-- ---------------------------------------------------------------------------
-- Al7an App - security hardening
--
-- Supabase default privileges grant EXECUTE on new public functions to anon
-- and authenticated. Trigger helpers do not need RPC access, so revoke it.
-- is_admin() must stay callable by authenticated users because RLS policies
-- invoke it. Pin search_path on set_updated_at() to satisfy the security
-- advisor.
-- ---------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

revoke all on function public.set_updated_at() from public, anon, authenticated;

revoke all on function public.handle_new_user() from public, anon, authenticated;
revoke all on function public.guard_profile_role() from public, anon, authenticated;
revoke all on function public.sync_profile_email() from public, anon, authenticated;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- Supabase-managed event trigger function. It cannot be called through RPC;
-- guard the revoke so this migration also works on projects without it.
do $$
begin
  if exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'rls_auto_enable'
  ) then
    revoke all on function public.rls_auto_enable() from public, anon, authenticated;
  end if;
end
$$;
