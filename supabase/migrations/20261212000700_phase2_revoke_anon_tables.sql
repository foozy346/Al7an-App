-- ---------------------------------------------------------------------------
-- Al7an App - revoke anonymous table privileges
--
-- Supabase grants table privileges to `anon` by default. RLS already denies
-- anonymous reads/writes because every policy targets `authenticated`, but
-- removing the grants adds defence in depth: an unauthenticated request fails
-- at the privilege check instead of relying on the absence of a policy.
--
-- `authenticated` keeps the explicit privileges granted by the Phase 1 and
-- Phase 2 RLS migrations. `service_role` keeps its own privileges and bypasses
-- RLS.
-- ---------------------------------------------------------------------------

revoke all on public.profiles from public, anon;
revoke all on public.stages from public, anon;
revoke all on public.classes from public, anon;
revoke all on public.occasions from public, anon;
revoke all on public.hymns from public, anon;

grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.stages to authenticated;
grant select, insert, update, delete on public.classes to authenticated;
grant select, insert, update, delete on public.occasions to authenticated;
grant select, insert, update, delete on public.hymns to authenticated;
