-- ---------------------------------------------------------------------------
-- RLS proof for Phase 1
--
-- A normal user may read/write only their own profile, stages and classes.
-- An admin may read/write every row.
--
-- Run with Supabase CLI: supabase test db
-- Or without Docker via: npm run db:test
-- ---------------------------------------------------------------------------

begin;

create extension if not exists pgtap with schema public;

select plan(29);

-- ---------------------------------------------------------------------------
-- Fixtures (as the database owner, which bypasses RLS)
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, raw_app_meta_data, raw_user_meta_data)
values
  (
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    'admin@al7an.test',
    '{"role":"admin"}'::jsonb,
    '{"full_name":"Admin"}'::jsonb
  ),
  (
    'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
    'user1@al7an.test',
    '{}'::jsonb,
    '{"full_name":"User One"}'::jsonb
  ),
  (
    'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
    'user2@al7an.test',
    '{}'::jsonb,
    '{"full_name":"User Two"}'::jsonb
  );

insert into public.stages (id, owner_id, name_ar, sort_order)
values
  ('10000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'مرحلة المستخدم الأول', 1),
  ('10000000-0000-4000-8000-000000000002', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'مرحلة المستخدم الثاني', 2),
  ('10000000-0000-4000-8000-000000000003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'مرحلة المدير', 3);

insert into public.classes (id, stage_id, owner_id, name_ar)
values
  ('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'فصل المستخدم الأول'),
  ('20000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000002', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'فصل المستخدم الثاني'),
  ('20000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'فصل المدير');

-- ---------------------------------------------------------------------------
-- Profiles are created by the auth.users trigger.
-- ---------------------------------------------------------------------------
select is(
  (
    select count(*)
    from public.profiles
    where id in (
      'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
      'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
    )
  ),
  3::bigint,
  'bootstrap trigger creates a profile for every auth user'
);

select is(
  (select count(*) from public.stages),
  3::bigint,
  'three fixture stages exist'
);

select is(
  (select count(*) from public.classes),
  3::bigint,
  'three fixture classes exist'
);

-- ---------------------------------------------------------------------------
-- User 1: read isolation
-- ---------------------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb","role":"authenticated"}',
  true
);
set local role authenticated;

select is(
  (select count(*) from public.profiles),
  1::bigint,
  'user reads exactly one profile'
);

select results_eq(
  $$ select email from public.profiles $$,
  $$ values ('user1@al7an.test'::text) $$,
  'user reads their own profile'
);

select is_empty(
  $$ select 1 from public.profiles where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc' $$,
  'user cannot read another profile'
);

select is(
  (select count(*) from public.stages),
  3::bigint,
  'user reads every stage so the library filters can show stage names'
);

select isnt_empty(
  $$ select 1 from public.stages where id = '10000000-0000-4000-8000-000000000002' $$,
  'user can read another stage name (the stage itself stays owner/admin writable)'
);

select is(
  (select count(*) from public.classes),
  1::bigint,
  'user reads only their own class'
);

select is_empty(
  $$ select 1 from public.classes where id = '20000000-0000-4000-8000-000000000002' $$,
  'user cannot read another class'
);

-- ---------------------------------------------------------------------------
-- User 1: write isolation
-- ---------------------------------------------------------------------------
select lives_ok(
  $$ update public.stages
     set name_ar = 'مرحلة محدثة'
     where id = '10000000-0000-4000-8000-000000000001' $$,
  'user can update their own stage'
);

select is_empty(
  $$ update public.stages
     set name_ar = 'hacked'
     where id = '10000000-0000-4000-8000-000000000002'
     returning id $$,
  'user cannot update another stage'
);

select is_empty(
  $$ delete from public.classes
     where id = '20000000-0000-4000-8000-000000000002'
     returning id $$,
  'user cannot delete another class'
);

select throws_ok(
  $$ insert into public.stages (owner_id, name_ar)
     values ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'غير مسموح') $$,
  '42501',
  null,
  'user cannot create a stage for another user'
);

select lives_ok(
  $$ insert into public.stages (name_ar)
     values ('مرحلة المستخدم') $$,
  'user can create their own stage using the default owner'
);

select lives_ok(
  $$ insert into public.classes (stage_id, name_ar)
     values ('10000000-0000-4000-8000-000000000001', 'فصل المستخدم') $$,
  'user can create a class under their own stage'
);

select throws_ok(
  $$ insert into public.classes (stage_id, owner_id, name_ar)
     values (
       '10000000-0000-4000-8000-000000000002',
       'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
       'غير مسموح'
     ) $$,
  '42501',
  null,
  'user cannot attach a class to another user stage'
);

select throws_ok(
  $$ update public.profiles
     set role = 'admin'
     where id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' $$,
  '42501',
  null,
  'user cannot promote themselves to admin'
);

select lives_ok(
  $$ update public.profiles
     set full_name = 'User One Updated'
     where id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb' $$,
  'user can update their own profile'
);

select is_empty(
  $$ update public.profiles
     set full_name = 'hacked'
     where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
     returning id $$,
  'user cannot update another profile'
);

reset role;

-- ---------------------------------------------------------------------------
-- Admin: full access
-- ---------------------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated"}',
  true
);
set local role authenticated;

select is(
  (select count(*) from public.profiles),
  3::bigint,
  'admin reads all profiles'
);

select is(
  (select count(*) from public.stages),
  4::bigint,
  'admin reads all stages, including rows created by a user'
);

select is(
  (select count(*) from public.classes),
  4::bigint,
  'admin reads all classes, including rows created by a user'
);

select lives_ok(
  $$ update public.stages
     set name_ar = 'تحديث إداري'
     where id = '10000000-0000-4000-8000-000000000001' $$,
  'admin can update any stage'
);

select lives_ok(
  $$ delete from public.classes
     where id = '20000000-0000-4000-8000-000000000002' $$,
  'admin can delete any class'
);

select lives_ok(
  $$ insert into public.stages (owner_id, name_ar)
     values ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'مرحلة إدارية') $$,
  'admin can create a stage on behalf of a user'
);

select lives_ok(
  $$ update public.profiles
     set role = 'admin'
     where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc' $$,
  'admin can change account roles'
);

select is(
  (
    select count(*)
    from public.profiles
    where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'
      and role = 'admin'
  ),
  1::bigint,
  'admin role change persisted'
);

select lives_ok(
  $$ update public.profiles
     set role = 'user'
     where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc' $$,
  'admin can demote an account back to user'
);

reset role;

select * from finish();
rollback;
