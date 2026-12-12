-- ---------------------------------------------------------------------------
-- Al7an App - Phase 3 library access
--
-- The mobile hymn library needs stage names for its filters. Signed-in users
-- may now read stages, while writes stay owner/admin scoped. Classes remain
-- owner scoped.
--
-- Extra indexes back the library's published-hymn queries by stage and
-- occasion. The app currently caches the whole published catalogue, but the
-- indexes keep future server-side filtering and admin pages cheap.
-- ---------------------------------------------------------------------------

drop policy if exists stages_select_authenticated on public.stages;
create policy stages_select_authenticated
  on public.stages
  for select
  to authenticated
  using (true);

create index if not exists hymns_published_stage_idx
  on public.hymns (stage_id, sort_order)
  where is_published;

create index if not exists hymns_published_occasion_idx
  on public.hymns (occasion_id, sort_order)
  where is_published;
