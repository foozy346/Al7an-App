-- ---------------------------------------------------------------------------
-- Al7an App - RLS initplan optimisation
--
-- Supabase's performance advisor flags policies that call auth.uid() or
-- public.is_admin() directly. Wrapping them in a scalar subquery lets the
-- planner evaluate the function once per statement instead of once per row.
-- The policy logic is unchanged.
-- ---------------------------------------------------------------------------

drop policy if exists profiles_select_own_or_admin on public.profiles;
create policy profiles_select_own_or_admin
  on public.profiles
  for select
  to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists profiles_insert_own_or_admin on public.profiles;
create policy profiles_insert_own_or_admin
  on public.profiles
  for insert
  to authenticated
  with check (
    (select public.is_admin())
    or (
      id = (select auth.uid())
      and role = 'user'::public.account_type
    )
  );

drop policy if exists profiles_update_own_or_admin on public.profiles;
create policy profiles_update_own_or_admin
  on public.profiles
  for update
  to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()))
  with check (
    (select public.is_admin())
    or (
      id = (select auth.uid())
      and role = 'user'::public.account_type
    )
  );

drop policy if exists profiles_delete_own_or_admin on public.profiles;
create policy profiles_delete_own_or_admin
  on public.profiles
  for delete
  to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists stages_select_own_or_admin on public.stages;
create policy stages_select_own_or_admin
  on public.stages
  for select
  to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists stages_insert_own_or_admin on public.stages;
create policy stages_insert_own_or_admin
  on public.stages
  for insert
  to authenticated
  with check (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists stages_update_own_or_admin on public.stages;
create policy stages_update_own_or_admin
  on public.stages
  for update
  to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()))
  with check (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists stages_delete_own_or_admin on public.stages;
create policy stages_delete_own_or_admin
  on public.stages
  for delete
  to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists classes_select_own_or_admin on public.classes;
create policy classes_select_own_or_admin
  on public.classes
  for select
  to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists classes_insert_own_or_admin on public.classes;
create policy classes_insert_own_or_admin
  on public.classes
  for insert
  to authenticated
  with check (
    (owner_id = (select auth.uid()) or (select public.is_admin()))
    and (
      (select public.is_admin())
      or exists (
        select 1
        from public.stages s
        where s.id = classes.stage_id
          and s.owner_id = (select auth.uid())
      )
    )
  );

drop policy if exists classes_update_own_or_admin on public.classes;
create policy classes_update_own_or_admin
  on public.classes
  for update
  to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()))
  with check (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists classes_delete_own_or_admin on public.classes;
create policy classes_delete_own_or_admin
  on public.classes
  for delete
  to authenticated
  using (owner_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists occasions_insert_admin on public.occasions;
create policy occasions_insert_admin
  on public.occasions
  for insert
  to authenticated
  with check ((select public.is_admin()));

drop policy if exists occasions_update_admin on public.occasions;
create policy occasions_update_admin
  on public.occasions
  for update
  to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists occasions_delete_admin on public.occasions;
create policy occasions_delete_admin
  on public.occasions
  for delete
  to authenticated
  using ((select public.is_admin()));

drop policy if exists hymns_select_published_or_admin on public.hymns;
create policy hymns_select_published_or_admin
  on public.hymns
  for select
  to authenticated
  using (is_published or (select public.is_admin()));

drop policy if exists hymns_insert_admin on public.hymns;
create policy hymns_insert_admin
  on public.hymns
  for insert
  to authenticated
  with check ((select public.is_admin()));

drop policy if exists hymns_update_admin on public.hymns;
create policy hymns_update_admin
  on public.hymns
  for update
  to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists hymns_delete_admin on public.hymns;
create policy hymns_delete_admin
  on public.hymns
  for delete
  to authenticated
  using ((select public.is_admin()));
