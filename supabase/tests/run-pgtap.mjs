#!/usr/bin/env node
/**
 * Runs the pgTAP suites without Docker by using PGlite (Postgres WASM).
 *
 * This is a convenience runner for machines that cannot run `supabase test db`.
 * It builds the minimal Supabase auth shim that the migrations and tests use,
 * applies every migration in order, then executes each test file.
 *
 * For a production parity check, still run `supabase test db` in CI with Docker.
 */
import { readFile, readdir } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { PGlite } from '@electric-sql/pglite';
import { pgtap } from '@electric-sql/pglite-pgtap';

const here = dirname(fileURLToPath(import.meta.url));
const supabaseDir = join(here, '..');
const migrationsDir = join(supabaseDir, 'migrations');
const testsDir = join(here, 'database');

const authShim = `
  create schema if not exists auth;

  -- The subset of Supabase's auth.users used by our migrations and tests.
  create table if not exists auth.users (
    id uuid primary key,
    email text,
    raw_app_meta_data jsonb not null default '{}'::jsonb,
    raw_user_meta_data jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
  );

  create or replace function auth.uid()
  returns uuid
  language sql
  stable
  as $$
    select nullif(
      coalesce(
        nullif(current_setting('request.jwt.claim.sub', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub'
      ),
      ''
    )::uuid;
  $$;

  do $$
  begin
    create role anon nologin noinherit;
  exception
    when duplicate_object then null;
  end
  $$;

  do $$
  begin
    create role authenticated nologin noinherit;
  exception
    when duplicate_object then null;
  end
  $$;

  grant usage on schema auth to anon, authenticated;
  grant execute on function auth.uid() to anon, authenticated;
  grant usage on schema public to anon, authenticated;
  alter default privileges in schema public
    grant execute on functions to anon, authenticated;

  -- Minimal Supabase Storage shim. The real project already owns this schema;
  -- PGlite needs just the tables/columns touched by our policies and tests.
  create schema if not exists storage;

  create table if not exists storage.buckets (
    id text primary key,
    name text not null,
    owner uuid,
    public boolean not null default false,
    file_size_limit bigint,
    allowed_mime_types text[],
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
  );

  create table if not exists storage.objects (
    id uuid primary key default gen_random_uuid(),
    bucket_id text not null references storage.buckets (id),
    name text not null,
    owner uuid,
    metadata jsonb,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
  );

  alter table storage.objects enable row level security;

  grant usage on schema storage to anon, authenticated;
  grant select, insert, update, delete on storage.objects to authenticated;
  grant select on storage.buckets to authenticated;
`;

function tapLines(results) {
  const lines = [];
  for (const result of results) {
    if (!result || !Array.isArray(result.rows)) continue;
    for (const row of result.rows) {
      const value = row?.[Object.keys(row)[0]];
      if (typeof value === 'string') {
        const line = value.trim();
        // Ignore incidental command output (e.g. set_config's return value)
        // and keep only TAP records.
        if (/^(ok\b|not ok\b|1\.\.\d+\b|#|Bail out!)/.test(line)) {
          lines.push(line);
        }
      }
    }
  }
  return lines;
}

async function main() {
  const db = new PGlite({ extensions: { pgtap } });
  let failures = 0;

  try {
    await db.exec(authShim);
    await db.exec('create extension if not exists pgtap with schema public;');

    const migrations = (await readdir(migrationsDir))
      .filter((file) => file.endsWith('.sql'))
      .sort();

    for (const migration of migrations) {
      const sql = await readFile(join(migrationsDir, migration), 'utf8');
      await db.exec(sql);
      console.log(`applied migration ${migration}`);
    }

    const tests = (await readdir(testsDir))
      .filter((file) => file.endsWith('.sql'))
      .sort();

    for (const test of tests) {
      const sql = await readFile(join(testsDir, test), 'utf8');
      let output;
      try {
        output = await db.exec(sql);
      } catch (error) {
        failures += 1;
        console.error(`\n${test}: SQL error`);
        console.error(error instanceof Error ? error.message : error);
        continue;
      }

      const lines = tapLines(output);
      console.log(`\n${test}`);
      for (const line of lines) {
        console.log(line);
      }

      const notOk = lines.filter((line) => line.startsWith('not ok'));
      const planLine = lines.find((line) => /^1\.\.\d+/.test(line));
      const okCount = lines.filter((line) => line.startsWith('ok ')).length;

      if (notOk.length > 0) {
        failures += notOk.length;
        console.error(`\n${test}: ${notOk.length} failing assertion(s)`);
      }

      if (!planLine) {
        failures += 1;
        console.error(`\n${test}: no TAP plan was produced`);
      } else {
        const planned = Number(planLine.slice(3));
        if (planned !== okCount && notOk.length === 0) {
          failures += 1;
          console.error(
            `\n${test}: planned ${planned} tests but observed ${okCount} passing assertions`,
          );
        }
      }
    }

    if (failures > 0) {
      console.error(`\n${failures} database test failure(s)`);
      process.exitCode = 1;
    } else {
      console.log('\nAll pgTAP database assertions passed.');
    }
  } finally {
    await db.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
