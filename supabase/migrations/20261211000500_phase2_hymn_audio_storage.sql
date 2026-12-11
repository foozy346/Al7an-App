-- ---------------------------------------------------------------------------
-- Al7an App - Phase 2 hymn audio storage
--
-- Private bucket, 25 MiB limit, audio-only MIME types.
-- Admins may upload/replace/delete. Every signed-in user may read.
-- ---------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'hymn-audio',
  'hymn-audio',
  false,
  26214400,
  array[
    'audio/mpeg',
    'audio/mp4',
    'audio/aac',
    'audio/x-m4a',
    'audio/wav',
    'audio/x-wav'
  ]
)
on conflict (id) do update
set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Any authenticated account can read hymn audio. Hymn metadata visibility is
-- still controlled by public.hymns.is_published.
drop policy if exists hymn_audio_select_authenticated on storage.objects;
create policy hymn_audio_select_authenticated
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'hymn-audio');

-- Only admins may add audio, and only with a supported extension.
drop policy if exists hymn_audio_insert_admin on storage.objects;
create policy hymn_audio_insert_admin
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'hymn-audio'
    and public.is_admin()
    and name ~* '\.(mp3|m4a|aac|wav)$'
  );

-- Replacing audio uses an update/upsert; keep the same admin and type checks.
drop policy if exists hymn_audio_update_admin on storage.objects;
create policy hymn_audio_update_admin
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'hymn-audio'
    and public.is_admin()
    and name ~* '\.(mp3|m4a|aac|wav)$'
  )
  with check (
    bucket_id = 'hymn-audio'
    and public.is_admin()
    and name ~* '\.(mp3|m4a|aac|wav)$'
  );

drop policy if exists hymn_audio_delete_admin on storage.objects;
create policy hymn_audio_delete_admin
  on storage.objects
  for delete
  to authenticated
  using (bucket_id = 'hymn-audio' and public.is_admin());
