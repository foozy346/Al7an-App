-- ---------------------------------------------------------------------------
-- RLS proof for Phase 2 content and hymn audio
--
-- Admin: full access to occasions, hymns and the hymn-audio bucket.
-- User: reads all occasions, only published hymns, and can read audio.
-- User: cannot insert/update/delete occasions, hymns or audio objects.
--
-- Run with Supabase CLI: supabase test db
-- Or without Docker via: npm run db:test
-- ---------------------------------------------------------------------------

begin;

create extension if not exists pgtap with schema public;

select plan(35);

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

insert into public.stages (id, owner_id, name_ar, sort_order)
values (
  '10000000-0000-4000-8000-000000000001',
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  'مرحلة الألحان',
  1
);

insert into public.occasions (id, name, type, sort_order)
values
  ('30000000-0000-4000-8000-000000000001', 'عيد الميلاد', 'feast', 1),
  ('30000000-0000-4000-8000-000000000002', 'الصوم الكبير', 'fasting', 2);

insert into public.hymns (
  id,
  title,
  stage_id,
  occasion_id,
  coptic_text,
  transliteration,
  arabic_text,
  is_published
)
values
  (
    '40000000-0000-4000-8000-000000000001',
    'لحن منشور',
    '10000000-0000-4000-8000-000000000001',
    '30000000-0000-4000-8000-000000000001',
    'Ⲡⲉⲛⲟⲩⲧ',
    'Penouth',
    'لحن منشور',
    true
  ),
  (
    '40000000-0000-4000-8000-000000000002',
    'لحن مسودة',
    '10000000-0000-4000-8000-000000000001',
    '30000000-0000-4000-8000-000000000002',
    'Ⲁⲙⲏⲛ',
    'Amen',
    'لحن مسودة',
    false
  );

insert into storage.objects (bucket_id, name)
values ('hymn-audio', 'fixtures/existing.mp3');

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
  (select count(*) from public.occasions),
  2::bigint,
  'two fixture occasions exist'
);

select is(
  (select count(*) from public.hymns),
  2::bigint,
  'two fixture hymns exist'
);

-- ---------------------------------------------------------------------------
-- User: read-only access
-- ---------------------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb","role":"authenticated"}',
  true
);
set local role authenticated;

select is(
  (select count(*) from public.occasions),
  2::bigint,
  'user reads every occasion'
);

select is(
  (select count(*) from public.hymns),
  1::bigint,
  'user reads only published hymns'
);

select is_empty(
  $$ select 1 from public.hymns where id = '40000000-0000-4000-8000-000000000002' $$,
  'user cannot read a draft hymn'
);

select throws_ok(
  $$ insert into public.hymns (title, stage_id)
     values ('غير مسموح', '10000000-0000-4000-8000-000000000001') $$,
  '42501',
  null,
  'user cannot insert a hymn'
);

select is_empty(
  $$ update public.hymns
     set title = 'hacked'
     where id = '40000000-0000-4000-8000-000000000001'
     returning id $$,
  'user cannot update a hymn'
);

select is_empty(
  $$ delete from public.hymns
     where id = '40000000-0000-4000-8000-000000000001'
     returning id $$,
  'user cannot delete a hymn'
);

select throws_ok(
  $$ insert into public.occasions (name)
     values ('غير مسموح') $$,
  '42501',
  null,
  'user cannot insert an occasion'
);

select is_empty(
  $$ update public.occasions
     set name = 'hacked'
     where id = '30000000-0000-4000-8000-000000000001'
     returning id $$,
  'user cannot update an occasion'
);

select is_empty(
  $$ delete from public.occasions
     where id = '30000000-0000-4000-8000-000000000001'
     returning id $$,
  'user cannot delete an occasion'
);

select is(
  (select count(*) from storage.objects where bucket_id = 'hymn-audio'),
  1::bigint,
  'user can read hymn audio objects'
);

select throws_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('hymn-audio', 'fixtures/user-upload.mp3') $$,
  '42501',
  null,
  'user cannot upload hymn audio'
);

select is_empty(
  $$ update storage.objects
     set name = 'fixtures/user-replaced.mp3'
     where name = 'fixtures/existing.mp3'
     returning id $$,
  'user cannot replace hymn audio'
);

select is_empty(
  $$ delete from storage.objects
     where name = 'fixtures/existing.mp3'
     returning id $$,
  'user cannot delete hymn audio'
);

reset role;

-- ---------------------------------------------------------------------------
-- Admin: full access to content
-- ---------------------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated"}',
  true
);
set local role authenticated;

select is(
  (select count(*) from public.hymns),
  2::bigint,
  'admin reads published and draft hymns'
);

select is(
  (select count(*) from public.occasions),
  2::bigint,
  'admin reads every occasion'
);

select lives_ok(
  $$ insert into public.occasions (id, name, type, sort_order)
     values (
       '30000000-0000-4000-8000-000000000003',
       'مناسبة إدارية',
       'joyful',
       3
     ) $$,
  'admin can insert an occasion'
);

select lives_ok(
  $$ update public.occasions
     set name = 'مناسبة محدثة'
     where id = '30000000-0000-4000-8000-000000000003' $$,
  'admin can update an occasion'
);

select lives_ok(
  $$ insert into public.hymns (id, title, stage_id, occasion_id, is_published)
     values (
       '40000000-0000-4000-8000-000000000003',
       'لحن إداري',
       '10000000-0000-4000-8000-000000000001',
       '30000000-0000-4000-8000-000000000003',
       false
     ) $$,
  'admin can insert a hymn'
);

select lives_ok(
  $$ update public.hymns
     set title = 'لحن إداري محدث', is_published = true
     where id = '40000000-0000-4000-8000-000000000003' $$,
  'admin can update a hymn'
);

select lives_ok(
  $$ delete from public.hymns
     where id = '40000000-0000-4000-8000-000000000003' $$,
  'admin can delete a hymn'
);

select lives_ok(
  $$ delete from public.occasions
     where id = '30000000-0000-4000-8000-000000000003' $$,
  'admin can delete an occasion'
);

-- ---------------------------------------------------------------------------
-- Admin: storage settings and full access
-- ---------------------------------------------------------------------------
select is(
  (select public from storage.buckets where id = 'hymn-audio'),
  false,
  'hymn-audio bucket is private'
);

select is(
  (select file_size_limit from storage.buckets where id = 'hymn-audio'),
  26214400::bigint,
  'hymn-audio bucket has a 25 MiB limit'
);

select ok(
  (
    select allowed_mime_types @> array['audio/mpeg', 'audio/wav']::text[]
    from storage.buckets
    where id = 'hymn-audio'
  ),
  'hymn-audio bucket allows MP3 and WAV MIME types'
);

select lives_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('hymn-audio', 'fixtures/admin-upload.mp3') $$,
  'admin can upload hymn audio'
);

select is(
  (
    select count(*)
    from storage.objects
    where bucket_id = 'hymn-audio'
      and name = 'fixtures/admin-upload.mp3'
  ),
  1::bigint,
  'admin can read uploaded hymn audio'
);

select lives_ok(
  $$ update storage.objects
     set name = 'fixtures/admin-upload-replaced.m4a'
     where name = 'fixtures/admin-upload.mp3' $$,
  'admin can replace hymn audio'
);

select lives_ok(
  $$ delete from storage.objects
     where name = 'fixtures/admin-upload-replaced.m4a' $$,
  'admin can delete hymn audio'
);

select throws_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('hymn-audio', 'fixtures/not-audio.txt') $$,
  '42501',
  null,
  'admin cannot upload an unsupported audio extension'
);

reset role;

-- ---------------------------------------------------------------------------
-- Privilege hardening: anonymous role cannot reach content tables at all
-- ---------------------------------------------------------------------------
select ok(
  not has_table_privilege('anon', 'public.occasions', 'select'),
  'anon has no select privilege on occasions'
);

select ok(
  not has_table_privilege('anon', 'public.hymns', 'select'),
  'anon has no select privilege on hymns'
);

select ok(
  has_table_privilege('authenticated', 'public.hymns', 'select'),
  'authenticated keeps select privilege on hymns'
);

select * from finish();
rollback;
