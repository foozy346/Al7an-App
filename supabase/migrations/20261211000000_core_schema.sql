-- ---------------------------------------------------------------------------
-- Al7an App - Phase 1 core schema
-- Tables: profiles, stages, classes
-- Account types: admin, user
-- ---------------------------------------------------------------------------

-- Enum used for the two account types.
do $$
begin
  create type public.account_type as enum ('admin', 'user');
exception
  when duplicate_object then null;
end
$$;

-- Keep updated_at in sync for every writable table.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- One profile per Supabase auth user.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  full_name text,
  phone text,
  avatar_url text,
  role public.account_type not null default 'user',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists profiles_email_key
  on public.profiles (lower(email))
  where email is not null;

-- Curriculum stages (e.g. primary, preparatory, secondary).
create table if not exists public.stages (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name_ar text not null check (length(btrim(name_ar)) > 0),
  name_en text,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists stages_owner_id_idx on public.stages (owner_id);
create index if not exists stages_sort_order_idx on public.stages (sort_order);

-- Classes belong to a stage.
create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  stage_id uuid not null references public.stages (id) on delete cascade,
  owner_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name_ar text not null check (length(btrim(name_ar)) > 0),
  name_en text,
  description text,
  teacher_name text,
  day_of_week smallint check (day_of_week between 0 and 6),
  starts_at time,
  duration_minutes integer check (duration_minutes is null or duration_minutes > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists classes_stage_id_idx on public.classes (stage_id);
create index if not exists classes_owner_id_idx on public.classes (owner_id);

-- updated_at triggers
drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists stages_set_updated_at on public.stages;
create trigger stages_set_updated_at
  before update on public.stages
  for each row execute function public.set_updated_at();

drop trigger if exists classes_set_updated_at on public.classes;
create trigger classes_set_updated_at
  before update on public.classes
  for each row execute function public.set_updated_at();
