-- ---------------------------------------------------------------------------
-- Al7an App - Phase 2 content row level security
--
-- Admins may do everything with occasions and hymns.
-- Signed-in users may read occasions and only published hymns.
-- Signed-in users cannot write either table.
-- Anonymous visitors have no access.
-- ---------------------------------------------------------------------------

alter table public.occasions enable row level security;
alter table public.hymns enable row level security;

grant select, insert, update, delete on public.occasions to authenticated;
grant select, insert, update, delete on public.hymns to authenticated;

-- ---------------------------------------------------------------------------
-- occasions
-- ---------------------------------------------------------------------------
drop policy if exists occasions_select_authenticated on public.occasions;
create policy occasions_select_authenticated
  on public.occasions
  for select
  to authenticated
  using (true);

drop policy if exists occasions_insert_admin on public.occasions;
create policy occasions_insert_admin
  on public.occasions
  for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists occasions_update_admin on public.occasions;
create policy occasions_update_admin
  on public.occasions
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists occasions_delete_admin on public.occasions;
create policy occasions_delete_admin
  on public.occasions
  for delete
  to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------------------
-- hymns
-- ---------------------------------------------------------------------------
drop policy if exists hymns_select_published_or_admin on public.hymns;
create policy hymns_select_published_or_admin
  on public.hymns
  for select
  to authenticated
  using (is_published or public.is_admin());

drop policy if exists hymns_insert_admin on public.hymns;
create policy hymns_insert_admin
  on public.hymns
  for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists hymns_update_admin on public.hymns;
create policy hymns_update_admin
  on public.hymns
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists hymns_delete_admin on public.hymns;
create policy hymns_delete_admin
  on public.hymns
  for delete
  to authenticated
  using (public.is_admin());
