-- ---------------------------------------------------------------------------
-- Al7an App - Phase 2 content schema
-- Tables: occasions, hymns
-- ---------------------------------------------------------------------------

-- Liturgical occasion categories.
do $$
begin
  create type public.occasion_type as enum (
    'annual',
    'fasting',
    'joyful',
    'holy_week',
    'feast'
  );
exception
  when duplicate_object then null;
end
$$;

create table if not exists public.occasions (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(btrim(name)) > 0),
  type public.occasion_type not null default 'annual',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists occasions_type_idx on public.occasions (type);
create index if not exists occasions_sort_order_idx on public.occasions (sort_order, name);

-- A hymn belongs to a stage and may be attached to a liturgical occasion.
-- Text columns default to empty so drafts can be saved before all three
-- translations/transliterations are ready; the dashboard requires at least one.
create table if not exists public.hymns (
  id uuid primary key default gen_random_uuid(),
  title text not null check (length(btrim(title)) > 0),
  stage_id uuid not null references public.stages (id) on delete restrict,
  occasion_id uuid references public.occasions (id) on delete set null,
  audio_path text,
  coptic_text text not null default '',
  transliteration text not null default '',
  arabic_text text not null default '',
  sort_order integer not null default 0,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists hymns_stage_id_idx on public.hymns (stage_id);
create index if not exists hymns_occasion_id_idx on public.hymns (occasion_id);
create index if not exists hymns_published_sort_idx
  on public.hymns (is_published, sort_order, title);

-- Keep updated_at accurate for both new tables.
drop trigger if exists occasions_set_updated_at on public.occasions;
create trigger occasions_set_updated_at
  before update on public.occasions
  for each row execute function public.set_updated_at();

drop trigger if exists hymns_set_updated_at on public.hymns;
create trigger hymns_set_updated_at
  before update on public.hymns
  for each row execute function public.set_updated_at();
