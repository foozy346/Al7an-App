-- ===========================================================================
-- Al7an App - DEVELOPMENT-ONLY marker
--
-- Creates the marker table that seed.dev.sql / seed.dev.down.sql check before
-- they touch any data. Run this once on a development database; never on a
-- production database.
--
--     psql "$DATABASE_URL" -f supabase/seed/dev-marker.sql
--
-- To retire a development database, drop the table again:
--
--     drop table public.al7an_dev_marker;
-- ===========================================================================

create table if not exists public.al7an_dev_marker (
  id boolean primary key default true check (id),
  note text not null default 'development',
  created_at timestamptz not null default now()
);

revoke all on table public.al7an_dev_marker from public, anon, authenticated;

insert into public.al7an_dev_marker (id, note)
values (true, 'development')
on conflict (id) do update set note = excluded.note;
