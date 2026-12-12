-- ---------------------------------------------------------------------------
-- RLS proof for Phase 3 library access
--
-- User: can read every stage (needed for filters) but still cannot write.
-- Admin: keeps write access; owner scoping is unchanged.
-- Anon: still has no stage privilege.
-- Indexes: the published-hymn lookup indexes exist.
--
-- Run with Supabase CLI: supabase test db
-- Or without Docker via: npm run db:test
-- ---------------------------------------------------------------------------

begin;

create extension if not exists pgtap with schema public;

select plan(15);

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
    'user@al7an.test',
    '{}'::jsonb,
    '{"full_name":"User"}'::jsonb
  );

insert into public.stages (id, owner_id, name_ar, name_en, sort_order)
values
  (
    '10000000-0000-4000-8000-000000000001',
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    'المرحلة الأولى',
    'Stage 1',
    1
  ),
  (
    '10000000-0000-4000-8000-000000000002',
    'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    'المرحلة الثانية',
    'Stage 2',
    2
  );

select is(
  (
    select count(*)
    from public.profiles
    where id in (
      'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    )
  ),
  2::bigint,
  'two fixture profiles exist'
);

select is(
  (select count(*) from public.stages),
  2::bigint,
  'two fixture stages exist'
);

-- ---------------------------------------------------------------------------
-- User: read stages, keep read-only
-- ---------------------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb","role":"authenticated"}',
  true
);
set local role authenticated;

select is(
  (select count(*) from public.stages),
  2::bigint,
  'user reads every stage for the library filters'
);

select is(
  (
    select name_ar
    from public.stages
    where id = '10000000-0000-4000-8000-000000000001'
  ),
  'المرحلة الأولى',
  'user reads the Arabic stage name'
);

select throws_ok(
  $$ insert into public.stages (owner_id, name_ar)
     values (
       'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
       'مرحلة ليست للمستخدم'
     ) $$,
  '42501',
  null,
  'user cannot insert a stage for another owner'
);

select is_empty(
  $$ update public.stages
     set name_ar = 'hacked'
     where id = '10000000-0000-4000-8000-000000000001'
     returning id $$,
  'user cannot update a stage'
);

select is_empty(
  $$ delete from public.stages
     where id = '10000000-0000-4000-8000-000000000001'
     returning id $$,
  'user cannot delete a stage'
);

-- ---------------------------------------------------------------------------
-- Admin: unchanged write access
-- ---------------------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated"}',
  true
);

select is(
  (select count(*) from public.stages),
  2::bigint,
  'admin reads every stage'
);

select lives_ok(
  $$ update public.stages
     set description = 'وصف محدث'
     where id = '10000000-0000-4000-8000-000000000001' $$,
  'admin can update a stage'
);

select lives_ok(
  $$ insert into public.stages (id, name_ar)
     values ('10000000-0000-4000-8000-000000000003', 'مرحلة إدارية') $$,
  'admin can insert a stage'
);

select lives_ok(
  $$ delete from public.stages
     where id = '10000000-0000-4000-8000-000000000003' $$,
  'admin can delete a stage'
);

reset role;

-- ---------------------------------------------------------------------------
-- Anonymous access stays closed
-- ---------------------------------------------------------------------------
select ok(
  not has_table_privilege('anon', 'public.stages', 'select'),
  'anon has no select privilege on stages'
);

select ok(
  has_table_privilege('authenticated', 'public.stages', 'select'),
  'authenticated keeps select privilege on stages'
);

select ok(
  exists (
    select 1
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'hymns'
      and indexname = 'hymns_published_stage_idx'
  ),
  'published hymn stage index exists'
);

select ok(
  exists (
    select 1
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'hymns'
      and indexname = 'hymns_published_occasion_idx'
  ),
  'published hymn occasion index exists'
);

select * from finish();
rollback;
