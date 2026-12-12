-- ===========================================================================
-- Al7an App - DEVELOPMENT-ONLY seed
--
-- DO NOT RUN THIS ON PRODUCTION.
--
-- This file is deliberately NOT referenced by supabase/config.toml,
-- supabase/seed.sql, or any migration. It refuses to run unless the database
-- contains the development marker table created on the Al7an development
-- project:
--
--     public.al7an_dev_marker (id = true, note = 'development')
--
-- A production database without that marker raises an exception before
-- touching any table.
--
-- It creates:
--   * admin@al7an.test / user@al7an.test (password: Al7anDev!2026)
--   * 2 stages, 2 occasions, 3 published hymns
--
-- The matching audio files live in supabase/seed/audio/. Upload them with:
--
--     node supabase/seed/upload-dev-audio.mjs
--
-- Remove everything with supabase/seed/seed.dev.down.sql.
-- ===========================================================================

do $$
declare
  marker_note text;
begin
  if to_regclass('public.al7an_dev_marker') is null then
    raise exception
      'Refusing to run the development seed: public.al7an_dev_marker is missing.';
  end if;

  execute 'select note from public.al7an_dev_marker where id = true'
    into marker_note;

  if marker_note is distinct from 'development' then
    raise exception
      'Refusing to run the development seed: the database is not marked as development.';
  end if;
end
$$;

-- ---------------------------------------------------------------------------
-- Accounts (fixed ids so the seed can be re-run safely)
-- ---------------------------------------------------------------------------
insert into auth.users (
  id,
  instance_id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  confirmation_token,
  recovery_token,
  email_change_token_new,
  email_change_token_current,
  email_change,
  phone_change,
  phone_change_token,
  reauthentication_token,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at
)
values
  (
    'a0000000-0000-4000-8000-000000000001',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'admin@al7an.test',
    crypt('Al7anDev!2026', gen_salt('bf')),
    now(),
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '{"provider":"email","providers":["email"],"role":"admin"}'::jsonb,
    '{"full_name":"مسؤول الألحان"}'::jsonb,
    now(),
    now()
  ),
  (
    'a0000000-0000-4000-8000-000000000002',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'user@al7an.test',
    crypt('Al7anDev!2026', gen_salt('bf')),
    now(),
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"مستخدم تجريبي"}'::jsonb,
    now(),
    now()
  )
on conflict (id) do update
set
  email = excluded.email,
  encrypted_password = excluded.encrypted_password,
  email_confirmed_at = coalesce(auth.users.email_confirmed_at, now()),
  confirmation_token = excluded.confirmation_token,
  recovery_token = excluded.recovery_token,
  email_change_token_new = excluded.email_change_token_new,
  email_change_token_current = excluded.email_change_token_current,
  email_change = excluded.email_change,
  phone_change = excluded.phone_change,
  phone_change_token = excluded.phone_change_token,
  reauthentication_token = excluded.reauthentication_token,
  raw_app_meta_data = excluded.raw_app_meta_data,
  raw_user_meta_data = excluded.raw_user_meta_data,
  updated_at = now();

-- `handle_new_user()` only runs on insert. Repair/ensure the profiles too.
--
-- The profile guard only lets admins create admin profiles. The seed runs as a
-- migration-style role without a JWT, so opt in to the same
-- `al7an.provisioning` escape hatch that handle_new_user() uses. The setting is
-- transaction-local, and putting it in the same block keeps it effective for the
-- guarded insert.
do $$
begin
  perform set_config('al7an.provisioning', 'on', true);

  insert into public.profiles (id, email, full_name, role)
  values
    (
      'a0000000-0000-4000-8000-000000000001',
      'admin@al7an.test',
      'مسؤول الألحان',
      'admin'
    ),
    (
      'a0000000-0000-4000-8000-000000000002',
      'user@al7an.test',
      'مستخدم تجريبي',
      'user'
    )
  on conflict (id) do update
  set email = excluded.email,
      full_name = excluded.full_name,
      role = excluded.role;

  perform set_config('al7an.provisioning', 'off', true);
end
$$;

-- ---------------------------------------------------------------------------
-- Content
-- ---------------------------------------------------------------------------
insert into public.stages (id, owner_id, name_ar, name_en, description, sort_order, is_active)
values
  (
    'b0000000-0000-4000-8000-000000000001',
    'a0000000-0000-4000-8000-000000000001',
    'المرحلة الأولى - ابتدائي',
    'Stage 1 - Primary',
    'مرحلة تجريبية للاختبار المحلي.',
    1,
    true
  ),
  (
    'b0000000-0000-4000-8000-000000000002',
    'a0000000-0000-4000-8000-000000000001',
    'المرحلة الثانية - إعدادي',
    'Stage 2 - Preparatory',
    'مرحلة تجريبية ثانية للاختبار المحلي.',
    2,
    true
  )
on conflict (id) do update
set owner_id = excluded.owner_id,
    name_ar = excluded.name_ar,
    name_en = excluded.name_en,
    description = excluded.description,
    sort_order = excluded.sort_order,
    is_active = excluded.is_active;

insert into public.occasions (id, name, type, sort_order)
values
  (
    'c0000000-0000-4000-8000-000000000001',
    'عيد الميلاد المجيد',
    'feast',
    1
  ),
  (
    'c0000000-0000-4000-8000-000000000002',
    'عيد القيامة المجيد',
    'feast',
    2
  )
on conflict (id) do update
set name = excluded.name,
    type = excluded.type,
    sort_order = excluded.sort_order;

insert into public.hymns (
  id,
  title,
  stage_id,
  occasion_id,
  audio_path,
  coptic_text,
  transliteration,
  arabic_text,
  sort_order,
  is_published
)
values
  (
    'd0000000-0000-4000-8000-000000000001',
    'المجد لله في الأعالي',
    'b0000000-0000-4000-8000-000000000001',
    'c0000000-0000-4000-8000-000000000001',
    'seed/hymn-1.wav',
    E'Ϯϣⲙⲟⲩ ⲛ̀ⲧⲉ ⲡⲁϫⲟⲉⲓⲥ\nⲠⲓⲙⲁⲕⲁⲣⲓⲟⲥ ⲛ̀ⲭⲱⲣⲉⲩⲉ',
    'Ti-shmou n-te pa-jois, Pi-makarios n-choreue',
    E'المجد لله في الأعالي،\nوعلى الأرض السلام، وبالناس المسرة.',
    1,
    true
  ),
  (
    'd0000000-0000-4000-8000-000000000002',
    'اليوم وُلد لنا',
    'b0000000-0000-4000-8000-000000000001',
    'c0000000-0000-4000-8000-000000000001',
    'seed/hymn-2.wav',
    E'Ⲡⲟⲟⲩ ⲁϥϫⲡⲟ ⲛⲁⲛ\nⲠⲓⲥⲱⲧⲏⲣ ⲡⲉⲛⲁϫⲟⲉⲓⲥ',
    'Pooou afjpo nan, Pi-soteer pen-jois',
    E'اليوم وُلد لنا المخلص،\nهو الرب يسوع المسيح.',
    2,
    true
  ),
  (
    'd0000000-0000-4000-8000-000000000003',
    'المسيح قام',
    'b0000000-0000-4000-8000-000000000002',
    'c0000000-0000-4000-8000-000000000002',
    'seed/hymn-3.wav',
    E'Ⲡⲓⲭⲣⲓⲥⲧⲟⲥ ⲁϥⲧⲱⲛϥ\nϦⲉⲛ ⲟⲩⲙⲉⲑⲛⲟⲩϯ',
    'Pi-khristos af-tonf, khen ou-met-nouti',
    E'المسيح قام من بين الأموات،\nوداس الموت بالموت.',
    1,
    true
  )
on conflict (id) do update
set title = excluded.title,
    stage_id = excluded.stage_id,
    occasion_id = excluded.occasion_id,
    audio_path = excluded.audio_path,
    coptic_text = excluded.coptic_text,
    transliteration = excluded.transliteration,
    arabic_text = excluded.arabic_text,
    sort_order = excluded.sort_order,
    is_published = excluded.is_published;
