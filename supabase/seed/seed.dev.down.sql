-- ===========================================================================
-- Al7an App - remove the DEVELOPMENT-ONLY seed
--
-- Same safety marker as seed.dev.sql. This deletes only the fixed ids created
-- by the seed and is safe to re-run.
-- ===========================================================================

do $$
declare
  marker_note text;
begin
  if to_regclass('public.al7an_dev_marker') is null then
    raise exception
      'Refusing to run the development seed cleanup: public.al7an_dev_marker is missing.';
  end if;

  execute 'select note from public.al7an_dev_marker where id = true'
    into marker_note;

  if marker_note is distinct from 'development' then
    raise exception
      'Refusing to run the development seed cleanup: the database is not marked as development.';
  end if;
end
$$;

delete from public.hymns
where id in (
  'd0000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000002',
  'd0000000-0000-4000-8000-000000000003'
);

delete from public.occasions
where id in (
  'c0000000-0000-4000-8000-000000000001',
  'c0000000-0000-4000-8000-000000000002'
);

delete from public.stages
where id in (
  'b0000000-0000-4000-8000-000000000001',
  'b0000000-0000-4000-8000-000000000002'
);

delete from auth.users
where id in (
  'a0000000-0000-4000-8000-000000000001',
  'a0000000-0000-4000-8000-000000000002'
);
