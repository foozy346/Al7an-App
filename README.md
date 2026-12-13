# Al7an App — ألحان

Arabic-first (RTL) platform for the deacons' school of **Saint George Roman Church, Nazlet Hanna**. Phase 1 delivered the foundation (Flutter mobile app, Next.js admin dashboard, Supabase backend with row-level security). Phase 2 adds complete content administration: stages, classes, occasions, hymns with three-column text, and private hymn audio storage. The mobile hymn library/player remains Phase 3.

---

## Contents

- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [1. Supabase setup](#1-supabase-setup)
- [2. Demo accounts and roles](#2-demo-accounts-and-roles)
- [3. Mobile app](#3-mobile-app)
- [4. Admin dashboard](#4-admin-dashboard)
- [Environment variables](#environment-variables)
- [Testing](#testing)
- [Security model (RLS)](#security-model-rls)
- [Project structure](#project-structure)
- [Current scope and limitations](#current-scope-and-limitations)
- [Troubleshooting](#troubleshooting)

---

## Architecture

| Layer | Tech | Folder |
| --- | --- | --- |
| Mobile | Flutter 3.50+, Material 3 (`material_ui`), `go_router`, `supabase_flutter`, ARB localization | `mobile/` |
| Admin | Next.js 15 (App Router), TypeScript, Tailwind CSS, `@supabase/ssr` | `admin/` |
| Backend | Supabase Postgres, Auth, RLS, migrations, pgTAP tests | `supabase/` |

Both clients sign in with **email + password** against the same Supabase Auth project. `public.profiles.role` (`admin` | `user`) decides where a session lands:

- Mobile: `admin` → admin screen, `user` → home screen with the 8-tile menu.
- Admin dashboard: `admin` → `/dashboard`, `user` → `/no-access`.

---

## Prerequisites

- **Flutter** 3.24+ (tested against 3.50.3) with Dart 3.9+.
- **Node.js** 20+ and npm.
- **Supabase project** (hosted) or the Supabase CLI + Docker for local development.
- Optional: Git.

> The repository contains a Docker-less pgTAP runner (`npm run db:test`) using PGlite, so you can verify RLS without Docker. For a real local stack, use `supabase start` / `supabase test db`.

---

## 1. Supabase setup

### Option A — hosted project (recommended for this phase)

1. Create a project at <https://supabase.com/dashboard>.
2. Install the Supabase CLI and link the project:

   ```bash
   supabase login
   supabase link --project-ref <your-project-ref>
   ```

3. Apply the migrations:

   ```bash
   supabase db push
   ```

   Or run the files in `supabase/migrations/` in order from the SQL editor:

   1. `20261211000000_core_schema.sql`
   2. `20261211000100_auth_helpers.sql`
   3. `20261211000200_rls.sql`
   4. `20261211000300_phase2_content_schema.sql`
   5. `20261211000400_phase2_content_rls.sql`
   6. `20261211000500_phase2_hymn_audio_storage.sql`
   7. `20261212000600_phase2_security_hardening.sql`
   8. `20261212000700_phase2_revoke_anon_tables.sql`
   9. `20261212000800_phase2_rls_initplan.sql`

   Migration 6 creates the private `hymn-audio` Storage bucket. Storage policies live on `storage.objects`, so it needs permission to manage Storage (the Supabase SQL editor and `supabase db push` both have it). Migrations 7–9 harden function privileges, revoke anonymous table access, and make RLS policies use initplans for better query plans.

4. Confirm email sign-in is enabled under **Authentication → Providers → Email**. For demo accounts, either disable email confirmation or confirm the addresses manually.

### Option B — local stack

```bash
supabase start
supabase db reset          # applies migrations + optional seed
```

`supabase/config.toml` is committed with the local ports and an Email provider that does not require confirmation. The API URL is `http://127.0.0.1:54321` (use `http://10.0.2.2:54321` from an Android emulator).

### Schema overview

- `profiles` — one row per `auth.users` row, created automatically by `handle_new_user()`. Holds `role`, `full_name`, `email`, `phone`, `avatar_url`.
- `stages` — curriculum stages (`name_ar`, `sort_order`, `is_active`, `owner_id`).
- `classes` — classes attached to a stage (`stage_id`, `name_ar`, `teacher_name`, schedule fields, `owner_id`).
- `occasions` — liturgical occasions (`name`, `type` = `annual | fasting | joyful | holy_week | feast`, `sort_order`).
- `hymns` — a hymn belongs to a stage and may optionally belong to an occasion. Holds `title`, `audio_path` (object path in `hymn-audio`), three text columns (`coptic_text`, `transliteration`, `arabic_text`), `sort_order`, and `is_published` (default `false`). Deleting a stage with hymns is blocked; deleting an occasion leaves its hymns with `occasion_id = null`.

All five tables have `created_at` / `updated_at`; `updated_at` is maintained by triggers.

### Storage

| Bucket | Visibility | Limit | Allowed types | Policies |
| --- | --- | --- | --- | --- |
| `hymn-audio` | Private | 25 MiB per file | `mp3`, `m4a`, `aac`, `wav` (MIME allowlist) | Admins upload/replace/delete; any signed-in user can read objects. |

The dashboard stores only the object path in `hymns.audio_path` and generates a one-hour signed URL when it needs a preview.

---

## 2. Demo accounts and roles

The project has **no sign-up UI**. Create users from **Authentication → Users → Add user** in the Supabase dashboard (or admin API), then promote an account to admin.

### Promote an existing account to admin

The role guard blocks role changes unless they come from an admin or from a trusted provisioning transaction. From the SQL editor, run the promotion in a single transaction:

```sql
begin;
select set_config('al7an.provisioning', 'on', true);
update public.profiles
set role = 'admin'
where email = 'admin@example.com';
commit;
```

### Create an admin directly through the auth trigger

`handle_new_user()` also accepts a trusted `role` in `raw_app_meta_data`:

```json
{ "role": "admin" }
```

New accounts default to `role = 'user'`, so creating a normal user in the dashboard is enough for the mobile home flow.

Suggested demo set:

| Email | Role | Expected result |
| --- | --- | --- |
| `admin@al7an.test` | `admin` | Mobile admin screen; web `/dashboard` |
| `user@al7an.test` | `user` | Mobile home screen; web `/no-access` |

---

## 3. Mobile app

```bash
cd mobile
flutter pub get
```

Create `mobile/.env` (copy `mobile/.env.example`):

```dotenv
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

Run:

```bash
flutter run
```

`mobile/.env` is declared as a Flutter asset, so create it (even empty) before building. Values passed with `--dart-define` take precedence over the file:

```bash
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

If configuration is missing, the app shows a friendly Arabic setup screen instead of crashing.

### Preview without Supabase

`mobile/tool/preview.dart` is a dev-only entrypoint that uses an in-memory fake auth repository, so the UI can be explored without credentials:

```bash
cd mobile
flutter run -d chrome -t tool/preview.dart
```

Sign in with `admin@al7an.test` for the admin experience, or any other valid email (for example `user@al7an.test`) with any non-empty password for the regular user experience.

### What is implemented

- Arabic-first RTL UI (`locale: ar`), Material 3, Tajawal font, light + dark themes.
- Localization files `lib/l10n/app_ar.arb` and `app_en.arb`; generated bindings via `flutter gen-l10n`.
- Email/password sign-in with Arabic validation and error messages.
- Session restoration on launch and role-aware routing (`/login`, `/home`, `/admin`).
- User home: navy header, status badge (“متصل الآن”), greeting, 8 service tiles, bottom navigation.
- Hymn library at `/home/hymns`: cached catalogue, stage/occasion filters, Arabic-aware search, reader, audio player and offline downloads. The other seven service tiles remain placeholders.
- Account tab with signed-in user details and sign-out.
- Admin mobile screen with role badge, management cards, and sign-out.

### Design notes

The landing screen follows the supplied reference: navy gradient header (`#002665` → `#0B3D91`), cream/sand background (`#FDF6EC` / `#F3E2CE`), gold accents (`#C9A24A`), rounded cards and a 2-column tile grid. The UI uses the Tajawal font under the SIL Open Font License (`assets/fonts/OFL.txt`).

### Hymn library, reader and audio (Phase 3)

- The library reads the published catalogue from Supabase into a Drift cache, refreshes on launch, on reconnect and on pull-to-refresh, and keeps cached hymns readable offline.
- Stage/occasion filters, Arabic-aware title search, audio/download badges and a live connectivity badge are available from `/home/hymns`.
- The reader shows Coptic (LTR, bundled **Noto Sans Coptic**), transliteration (LTR) and Arabic (RTL) text. Each column can be hidden; the font size and column choices persist on the device.
- Playback uses `just_audio`, with `audio_service` for Android/iOS background playback and lock-screen controls. Controls include play/pause, seek, `0.75x`/`1x`/`1.25x`, loop off/whole-hymn/selected segment.
- Online audio is played from a one-hour signed Storage URL. Once a hymn is downloaded, the resolver prefers the local file, so playback keeps working offline after the signed URL expires.
- Downloads are stored under the app documents directory (`hymns/<hymn-id>.<ext>`) with progress tracked in Drift. You can download one hymn, the filtered list, a whole stage or a whole occasion; in-flight downloads can be cancelled and failed ones retried.
- Downloads are enabled on Android, iOS and desktop. The web build hides the download actions because the browser has no writable app documents directory; streaming playback still works.
- The downloads screen (`/home/hymns/storage`) lists saved hymns with their sizes, the total space used, a delete action per hymn and **delete all**. Removing a download deletes both the file and its Drift row.
- The bundled `seed/hymn-*.wav` recordings keep the download flow testable without uploading real audio.

#### Android foreground service

Already configured in `mobile/android/app/src/main/`:

- `AndroidManifest.xml` declares `INTERNET`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `POST_NOTIFICATIONS`, the `com.ryanheise.audioservice.AudioService` service (`foregroundServiceType="mediaPlayback"`) and the `MediaButtonReceiver` receiver.
- `MainActivity.kt` extends `com.ryanheise.audioservice.AudioServiceActivity`.

Do not remove these entries: without them playback stops when the app is backgrounded and media buttons are ignored.

#### iOS background audio

`mobile/ios/Runner/Info.plist` declares `UIBackgroundModes` → `audio`. In Xcode, also enable the **Audio, AirPlay, and Picture in Picture** background mode for the Runner target (Signing & Capabilities → Background Modes). `just_audio`/`audio_service` then keep playback and the lock-screen controls alive.

#### Audio checks that need a real device

Background playback, lock-screen controls, audio-focus interruptions and airplane-mode playback cannot be verified by widget tests. They stay in the manual device checklist in `PROGRESS.md`.

---

## 4. Admin dashboard

```bash
cd admin
npm install
```

Create `admin/.env.local` (copy `admin/.env.local.example`):

```dotenv
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

Run:

```bash
npm run dev        # http://localhost:3000
npm run build      # production build
npm start
```

### What is implemented

- Arabic RTL sign-in screen with brand panel and clear Arabic validation and error messages.
- Supabase browser client for sign-in and server client for protected pages.
- Middleware refreshes the session, protects `/dashboard`, and prevents an admin from seeing `/no-access` (and vice versa).
- Admin-only dashboard with live counts for stages, classes, occasions, hymns and profiles, account details, and sign-out.
- `/no-access` screen for authenticated non-admin accounts.
- Root `/` redirects to the correct destination based on role.

### Content admin (Phase 2)

Every page under `/dashboard` re-checks `profiles.role = 'admin'` on the server; the middleware is only a UX guard. Every mutation repeats that check in its server action, so a non-admin cannot bypass the UI.

| Route | Purpose |
| --- | --- |
| `/dashboard/stages`, `/new`, `/[id]/edit` | List/create/edit stages. |
| `/dashboard/classes`, `/new`, `/[id]/edit` | List/create/edit classes belonging to a stage. |
| `/dashboard/occasions`, `/new`, `/[id]/edit` | List/create/edit liturgical occasions. |
| `/dashboard/hymns` | Search by title, filter by stage and occasion, publish/unpublish, paginate (10 per page). |
| `/dashboard/hymns/new`, `/[id]/edit` | Hymn editor with the three text columns and audio upload. |
| `POST /api/hymns/audio` | Admin-checked same-origin upload endpoint used by XHR to report progress. |

- All forms use Zod schemas (`admin/src/lib/validation/content.ts`) and show Arabic field-level errors plus Arabic success/error messages.
- Destructive actions go through a confirmation dialog that names the item.
- The hymn editor lays out Coptic and transliteration left-to-right and Arabic right-to-left. Coptic uses **Noto Sans Coptic** (SIL OFL), served locally from `admin/public/fonts/`. To swap the font, replace the font file and update the `fontFamily` mapping in `tailwind.config.ts` / `globals.css`.
- Audio upload shows percentage progress, then an in-page `<audio>` preview. Replacing or removing audio updates `audio_path`; saving the hymn deletes the previous object once it is no longer referenced. Deleting a hymn deletes its audio object.
- No new environment variables are required: the dashboard uses the signed-in admin session for Storage and tables (no service-role key in the app).

---

## Environment variables

| Variable | Where | Required | Purpose |
| --- | --- | --- | --- |
| `SUPABASE_URL` | `mobile/.env` | Yes | Supabase project URL. |
| `SUPABASE_ANON_KEY` | `mobile/.env` | Yes | Public anon key. Only public keys may ship in the app. |
| `NEXT_PUBLIC_SUPABASE_URL` | `admin/.env.local` | Yes | Supabase project URL. |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | `admin/.env.local` | Yes | Public anon key. |
| `SUPABASE_SERVICE_ROLE_KEY` | root `.env.example` only | No | Server-only admin tasks; never expose to mobile/browser. |
| `SUPABASE_PROJECT_ID` | root `.env.example` only | No | CLI linking convenience. |
| `SUPABASE_DB_PASSWORD` | root `.env.example` only | No | CLI/database administration. |
| `FCM_PROJECT_ID` | root `.env.example` only | Deferred | Firebase Cloud Messaging project. |
| `FCM_CLIENT_EMAIL` | root `.env.example` only | Deferred | FCM service account email. |
| `FCM_PRIVATE_KEY` | root `.env.example` only | Deferred | FCM private key; server-side only. |

Mobile uses `dart-define` first, then `.env`. Never commit real keys; `.env*` files are ignored, with the two example files whitelisted. **Phase 2 introduces no new variables**: hymn audio is uploaded through the admin's authenticated session, not a service-role key.

---

## Testing

### Database / RLS (pgTAP)

```bash
npm install
npm run db:test
```

The runner boots an in-memory Postgres (PGlite) with a minimal `storage` shim, applies every migration, creates a minimal `auth` shim, and runs both suites in `supabase/tests/database/`. It currently proves **79 assertions**:

`001_rls.test.sql` (29) covers Phase 1:

- unauthenticated access is denied;
- a user can read/write only their own profile, stages and classes;
- a user cannot read or modify another user's rows;
- a user cannot promote themselves or insert an admin profile;
- an admin can read/write every row and change roles;
- class inserts require ownership of the parent stage for non-admins.

`002_content_rls.test.sql` (35) covers Phase 2:

- a user reads every occasion but only published hymns;
- a user cannot insert/update/delete occasions, hymns or audio objects;
- an admin can read drafts and perform every occasion/hymn write;
- `hymn-audio` is private, capped at 25 MiB, and accepts the documented audio MIME types;
- an admin can upload, read, replace and delete audio, and cannot upload an unsupported extension;
- `anon` has no table privileges, while `authenticated` keeps its content grants.

`003_library_access.test.sql` (15) covers Phase 3:

- an authenticated user reads every stage (needed for library filters) but still cannot insert, update or delete stages;
- an admin keeps full stage write access;
- `anon` has no stage select privilege and `authenticated` keeps it;
- the published-hymn stage/occasion indexes exist.

With Docker available, run the same suites against the real stack:

```bash
supabase test db
```

> The PGlite runner shims Storage. Real bucket behavior, signed URLs, and browser uploads must be smoke-tested against a live Supabase project; see `PROGRESS.md`.

### Mobile

```bash
cd mobile
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Widget tests cover:

- Arabic sign-in screen with no session;
- admin sign-in → admin screen, user sign-in → home screen;
- restored admin/user sessions;
- invalid-credential error handling;
- sign-out;
- home header, status badge, all 8 tiles, 4-item bottom navigation;
- RTL + dark mode;
- tile and bottom-navigation placeholders;
- account placeholder with signed-in identity and sign-out;
- hymn library filters and diacritic-insensitive Arabic search;
- live connectivity badge, cached/offline list, download and retry indicators;
- reader columns, hidden columns, saved font size, deep-link loading and not-found;
- player play/pause, speed, loop modes and segment bounds;
- download manager success, failure, retry, cancel, delete and local-file resolution;
- downloads screen sizes, empty state and delete.

### Admin

```bash
cd admin
npm run format:check
npm run lint
npm test
npm run build
```

Vitest + Testing Library cover 5 files / 32 tests: admin sign-in redirect to `/dashboard`, non-admin redirect to `/no-access`, invalid credentials, profile-load failure, role-to-path mapping, Zod validation for stages/classes/occasions/hymns, hymn filter/pagination helpers, server actions (admin allowed; signed-in user and signed-out visitor rejected), and the hymn form (three text fields and directions, upload progress, preview, validation error, server error, and audio removal).

---

## Security model (RLS)

RLS is enabled on `profiles`, `stages`, `classes`, `occasions` and `hymns`; Storage policies protect `storage.objects` for `hymn-audio`.

**Phase 1 tables**

- **Anonymous** users have no table grants and no policies, so unauthenticated requests fail at the privilege check.
- **Authenticated users** can `select`/`insert`/`update`/`delete` only rows they own (`profiles.id = auth.uid()`, `stages.owner_id = auth.uid()`, `classes.owner_id = auth.uid()`).
- **Admins** (`profiles.role = 'admin'`) bypass ownership checks for all Phase 1 tables.
- Profile inserts must be self-owned with `role = 'user'` unless the caller is an admin.
- Profile updates keep `role = 'user'` for non-admins; a trigger and the RLS `WITH CHECK` both block self-promotion.
- Class inserts by non-admins additionally require ownership of the parent stage.

**Phase 2 content**

- **Signed-in users** can read every occasion, but only hymns where `is_published = true`.
- Signed-in users cannot insert, update or delete occasions or hymns.
- **Admins** have full read/write access to both tables (including drafts).
- Any signed-in user can read objects in `hymn-audio`, but only admins can insert, update/replace or delete them, and object names must end in `mp3`, `m4a`, `aac` or `wav`.
- The bucket is private, so reads use short-lived signed URLs. Hymn metadata visibility is still governed by `is_published`; the audio policies do not publish drafts by themselves.

**Shared helpers**

- `is_admin()` is `security definer` with a fixed `search_path` to read the caller's role without RLS recursion. Policies wrap it and `auth.uid()` in scalar subqueries so each is evaluated once per statement rather than once per row.
- `handle_new_user()` is `security definer` and only creates profiles for the row being inserted.
- The admin dashboard reads counts and content through the admin's own session, so RLS is exercised in production.

> Phase 1 deliberately keeps stages/classes owner-scoped. Shared curriculum visibility for all authenticated users remains deferred.

---

## Project structure

```text
Al7an App/
├── admin/                     # Next.js 15 admin dashboard
│   ├── public/fonts/          # Tajawal + Noto Sans Coptic (OFL)
│   ├── src/app/api/hymns/     # Admin-checked audio upload endpoint
│   ├── src/app/dashboard/     # Stages, classes, occasions, hymns CRUD
│   ├── src/components/admin/  # Forms, delete confirm, publish toggle, upload field
│   ├── src/lib/actions/       # Server actions (admin re-check + Zod)
│   ├── src/lib/auth/          # Role → path mapping + server admin guard
│   ├── src/lib/supabase/      # Browser and server clients
│   ├── src/lib/validation/    # Zod content schemas
│   ├── src/middleware.ts      # Session refresh + route guards
│   └── vitest.config.ts
├── mobile/                    # Flutter app (Phase 3 hymn library not started)
│   ├── assets/fonts/          # Tajawal
│   ├── lib/core/              # config, router, theme, shared widgets
│   ├── lib/features/auth/     # repository, controller, sign-in screen
│   ├── lib/features/home/     # home/admin/placeholder screens + widgets
│   ├── lib/l10n/              # ARB files + generated localizations
│   └── test/                  # routing and home widget tests
├── supabase/
│   ├── config.toml
│   ├── migrations/            # core schema → auth helpers → RLS → content + storage
│   └── tests/                 # pgTAP suites (Phase 1 + Phase 2) + PGlite runner
├── .env.example
├── PROGRESS.md                # living handoff / checklist
└── package.json               # root helper scripts (db + admin passthrough)
```

---

## Current scope and limitations

- **No sign-up UI.** Accounts are provisioned by an administrator.
- **Phase 2 is web-admin only.** The mobile app still shows placeholders for hymns; the mobile hymn library/player is Phase 3.
- **Owner-scoped curriculum.** Shared readability for all authenticated users is deferred.
- **No FCM.** Firebase Cloud Messaging, notifications, and deep links remain deferred. Variables are documented and reserved.
- **No password reset screen.** Use Supabase Auth emails/dashboard.
- **Manual content seeding.** A fresh database has no occasions or hymns until an admin creates them; there is no seed data.
- The admin dashboard is web-only; the mobile admin screen is a status shell.

---

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| Mobile shows “إعداد التطبيق” | `mobile/.env` is missing/empty or keys are wrong. Re-run `flutter run` after editing. |
| `invalid_credentials` on a fresh account | Confirm the email in Supabase Auth, or disable email confirmation for local demos. |
| Web sign-in succeeds but `/dashboard` bounces to `/login` | Check that cookies are enabled, the middleware is running, and `NEXT_PUBLIC_*` values are present at build/run time. |
| A non-admin sees `/no-access` | Expected. Promote the account to `admin` using the transaction in [Demo accounts](#2-demo-accounts-and-roles). |
| `npm run db:test` fails to load PGlite | Run `npm install` at the repository root; Node 20+ is required. |
| Audio upload says “تعذر رفع الملف الصوتي” | Confirm migrations through `20261212000800…` ran, the `hymn-audio` bucket exists, and the signed-in account is `admin`. |
| Audio preview does not play | The bucket is private; previews use a one-hour signed URL. Save the hymn and reopen the editor, or check the browser console for a Storage error. |
| Hymn list shows no rows after adding content | Drafts are visible only to admins. Check the publish toggle and any active stage/occasion filters. |
| Flutter analyze complains about generated l10n | Run `flutter gen-l10n` (or `flutter pub get`) before analyzing. |
