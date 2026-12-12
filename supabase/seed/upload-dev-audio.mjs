// ===========================================================================
// Al7an App - upload the DEVELOPMENT-ONLY seed audio files.
//
// Reads SUPABASE_URL / SUPABASE_ANON_KEY from the ignored mobile/.env (or
// environment variables), signs in as admin@al7an.test, and uploads the tiny
// WAV files from supabase/seed/audio to the private hymn-audio bucket.
//
// This script never prints a key or token. It is safe to re-run (x-upsert).
//
// Run seed.dev.sql first, then:
//     node supabase/seed/upload-dev-audio.mjs
// ===========================================================================

import { readFileSync, readdirSync } from 'node:fs';
import { basename, join } from 'node:path';

const root = new URL('../../', import.meta.url);

function readEnvFile(relativePath) {
  try {
    const text = readFileSync(new URL(relativePath, root), 'utf8');
    const values = {};
    for (const line of text.split(/\r?\n/)) {
      const match = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
      if (match) {
        values[match[1]] = match[2].replace(/^["']|["']$/g, '');
      }
    }
    return values;
  } catch {
    return {};
  }
}

const mobileEnv = readEnvFile('mobile/.env');
const supabaseUrl =
  process.env.SUPABASE_URL ?? mobileEnv.SUPABASE_URL ?? '';
const publishableKey =
  process.env.SUPABASE_ANON_KEY ?? mobileEnv.SUPABASE_ANON_KEY ?? '';
const email = process.env.AL7AN_DEV_ADMIN_EMAIL ?? 'admin@al7an.test';
const password = process.env.AL7AN_DEV_ADMIN_PASSWORD ?? 'Al7anDev!2026';

if (!supabaseUrl || !publishableKey) {
  console.error(
    'Missing SUPABASE_URL / SUPABASE_ANON_KEY. Populate mobile/.env or pass them as environment variables.',
  );
  process.exit(1);
}

const authResponse = await fetch(
  `${supabaseUrl}/auth/v1/token?grant_type=password`,
  {
    method: 'POST',
    headers: {
      apikey: publishableKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email, password }),
  },
);

if (!authResponse.ok) {
  console.error(
    `Sign-in failed (${authResponse.status}). Run seed.dev.sql first and check the email/password.`,
  );
  process.exit(1);
}

const auth = await authResponse.json();
const token = auth.access_token;
if (!token) {
  console.error('Sign-in succeeded but no access token was returned.');
  process.exit(1);
}

const audioDir = new URL('supabase/seed/audio/', root);
const files = readdirSync(audioDir).filter((name) => name.endsWith('.wav'));

for (const name of files) {
  const bytes = readFileSync(new URL(name, audioDir));
  const objectPath = `seed/${basename(name)}`;
  const upload = await fetch(
    `${supabaseUrl}/storage/v1/object/hymn-audio/${objectPath}`,
    {
      method: 'POST',
      headers: {
        apikey: publishableKey,
        Authorization: `Bearer ${token}`,
        'Content-Type': 'audio/wav',
        'x-upsert': 'true',
        'cache-control': '3600',
      },
      body: bytes,
    },
  );

  if (!upload.ok) {
    const body = await upload.text();
    console.error(`Upload failed for ${objectPath} (${upload.status}): ${body}`);
    process.exit(1);
  }

  console.log(`uploaded ${objectPath} (${bytes.length} bytes)`);
}

console.log('Seed audio upload complete.');
