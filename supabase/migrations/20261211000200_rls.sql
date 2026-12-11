-- ---------------------------------------------------------------------------
-- Al7an App - Phase 1 Row Level Security
--
-- A signed-in user can read/write only rows they own.
-- An admin can read/write every row.
-- Anonymous visitors have no access.
-- ---------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.stages enable row level security;
alter table public.classes enable row level security;

-- Explicit privileges; RLS still filters every row.
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.stages to authenticated;
grant select, insert, update, delete on public.classes to authenticated;

-- ---------------------------------------------------------------------------
-- profiles: the owner is profiles.id
-- ---------------------------------------------------------------------------
drop policy if exists profiles_select_own_or_admin on public.profiles;
create policy profiles_select_own_or_admin
  on public.profiles
  for select
  to authenticated
  using (id = auth.uid() or public.is_admin());

drop policy if exists profiles_insert_own_or_admin on public.profiles;
create policy profiles_insert_own_or_admin
  on public.profiles
  for insert
  to authenticated
  with check (
    public.is_admin()
    or (id = auth.uid() and role = 'user'::public.account_type)
  );

drop policy if exists profiles_update_own_or_admin on public.profiles;
create policy profiles_update_own_or_admin
  on public.profiles
  for update
  to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (
    public.is_admin()
    or (id = auth.uid() and role = 'user'::public.account_type)
  );

drop policy if exists profiles_delete_own_or_admin on public.profiles;
create policy profiles_delete_own_or_admin
  on public.profiles
  for delete
  to authenticated
  using (id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------------------
-- stages: owner_id is the owner
-- ---------------------------------------------------------------------------
drop policy if exists stages_select_own_or_admin on public.stages;
create policy stages_select_own_or_admin
  on public.stages
  for select
  to authenticated
  using (owner_id = auth.uid() or public.is_admin());

drop policy if exists stages_insert_own_or_admin on public.stages;
create policy stages_insert_own_or_admin
  on public.stages
  for insert
  to authenticated
  with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists stages_update_own_or_admin on public.stages;
create policy stages_update_own_or_admin
  on public.stages
  for update
  to authenticated
  using (owner_id = auth.uid() or public.is_admin())
  with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists stages_delete_own_or_admin on public.stages;
create policy stages_delete_own_or_admin
  on public.stages
  for delete
  to authenticated
  using (owner_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------------------
-- classes: owner_id is the owner
-- ---------------------------------------------------------------------------
drop policy if exists classes_select_own_or_admin on public.classes;
create policy classes_select_own_or_admin
  on public.classes
  for select
  to authenticated
  using (owner_id = auth.uid() or public.is_admin());

drop policy if exists classes_insert_own_or_admin on public.classes;
create policy classes_insert_own_or_admin
  on public.classes
  for insert
  to authenticated
  with check (
    (owner_id = auth.uid() or public.is_admin())
    and (
      public.is_admin()
      or exists (
        select 1
        from public.stages s
        where s.id = classes.stage_id
          and s.owner_id = auth.uid()
      )
    )
  );

drop policy if exists classes_update_own_or_admin on public.classes;
create policy classes_update_own_or_admin
  on public.classes
  for update
  to authenticated
  using (owner_id = auth.uid() or public.is_admin())
  with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists classes_delete_own_or_admin on public.classes;
create policy classes_delete_own_or_admin
  on public.classes
  for delete
  to authenticated
  using (owner_id = auth.uid() or public.is_admin());
