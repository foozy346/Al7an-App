# Al7an App — ألحان

Arabic-first (RTL) platform for the deacons' school of **Saint George Roman Church, Nazlet Hanna**. Phase 1 delivers the foundation: a Flutter mobile app, a Next.js admin dashboard, and a Supabase backend with row-level security.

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
- [Phase 1 scope and limitations](#phase-1-scope-and-limitations)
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

   Or run the three files in `supabase/migrations/` in order from the SQL editor:

   1. `20261211000000_core_schema.sql`
   2. `20261211000100_auth_helpers.sql`
   3. `20261211000200_rls.sql`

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

All three tables have `created_at` / `updated_at`; `updated_at` is maintained by triggers.

---

## 2. Demo accounts and roles

Phase 1 has **no sign-up UI**. Create users from **Authentication → Users → Add user** in the Supabase dashboard (or admin API), then promote an account to admin.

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
- Eight placeholder screens (Coptic lessons, hymns, liturgical material, memorization, central library, attendance, achievements, recitations).
- Account tab with signed-in user details and sign-out.
- Admin mobile screen with role badge, management cards, and sign-out.

### Design notes

The landing screen follows the supplied reference: navy gradient header (`#002665` → `#0B3D91`), cream/sand background (`#FDF6EC` / `#F3E2CE`), gold accents (`#C9A24A`), rounded cards and a 2-column tile grid. The UI uses the Tajawal font under the SIL Open Font License (`assets/fonts/OFL.txt`).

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
- Admin-only dashboard with live counts for stages, classes and profiles, account details, and sign-out.
- `/no-access` screen for authenticated non-admin accounts.
- Root `/` redirects to the correct destination based on role.

All mutations (create/edit stages, classes, users) are intentionally deferred to Phase 2.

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
| `FCM_PROJECT_ID` | root `.env.example` only | Phase 2 | Firebase Cloud Messaging project. |
| `FCM_CLIENT_EMAIL` | root `.env.example` only | Phase 2 | FCM service account email. |
| `FCM_PRIVATE_KEY` | root `.env.example` only | Phase 2 | FCM private key; server-side only. |

Mobile uses `dart-define` first, then `.env`. Never commit real keys; `.env*` files are ignored, with the two example files whitelisted.

---

## Testing

### Database / RLS (pgTAP)

```bash
npm install
npm run db:test
```

The runner boots an in-memory Postgres (PGlite), applies the three migrations, creates a minimal `auth` shim, and runs `supabase/tests/database/001_rls.test.sql`. It currently proves **29 assertions**, including:

- unauthenticated access is denied;
- a user can read/write only their own profile, stages and classes;
- a user cannot read or modify another user's rows;
- a user cannot promote themselves or insert an admin profile;
- an admin can read/write every row and change roles;
- class inserts require ownership of the parent stage for non-admins.

With Docker available, run the same suite against the real stack:

```bash
supabase test db
```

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
- account placeholder with signed-in identity and sign-out.

### Admin

```bash
cd admin
npm run format:check
npm run lint
npm test
npm run build
```

Vitest + Testing Library cover admin sign-in redirect to `/dashboard`, non-admin redirect to `/no-access`, validation, invalid credentials, profile-load failure, and role-to-path mapping.

---

## Security model (RLS)

RLS is enabled on `profiles`, `stages` and `classes`.

- **Anonymous** users have no table access.
- **Authenticated users** can `select`/`insert`/`update`/`delete` only rows they own (`profiles.id = auth.uid()`, `stages.owner_id = auth.uid()`, `classes.owner_id = auth.uid()`).
- **Admins** (`profiles.role = 'admin'`) bypass ownership checks for all three tables.
- Profile inserts must be self-owned with `role = 'user'` unless the caller is an admin.
- Profile updates keep `role = 'user'` for non-admins; a trigger and the RLS `WITH CHECK` both block self-promotion.
- Class inserts by non-admins additionally require ownership of the parent stage.
- `is_admin()` is `security definer` with a fixed `search_path` to read the caller's role without RLS recursion.
- `handle_new_user()` is `security definer` and only creates profiles for the row being inserted.
- The admin dashboard reads aggregate counts through the admin's own session, so RLS is exercised in production.

> Phase 1 deliberately keeps stages/classes owner-scoped. Shared curriculum visibility for all authenticated users is a documented Phase 2 change.

---

## Project structure

```text
Al7an App/
├── admin/                     # Next.js 15 admin dashboard
│   ├── public/fonts/          # Tajawal font files
│   ├── src/app/               # App Router pages (login, dashboard, no-access, signout)
│   ├── src/components/        # Sign-in form + tests
│   ├── src/lib/auth/          # Role → path mapping
│   ├── src/lib/supabase/      # Browser and server clients
│   ├── src/middleware.ts      # Session refresh + route guards
│   └── vitest.config.ts
├── mobile/                    # Flutter app
│   ├── assets/fonts/          # Tajawal
│   ├── lib/core/              # config, router, theme, shared widgets
│   ├── lib/features/auth/     # repository, controller, sign-in screen
│   ├── lib/features/home/     # home/admin/placeholder screens + widgets
│   ├── lib/l10n/              # ARB files + generated localizations
│   └── test/                  # routing and home widget tests
├── supabase/
│   ├── config.toml
│   ├── migrations/            # schema → auth helpers → RLS
│   └── tests/                 # pgTAP suite + PGlite runner
├── .env.example
├── PROGRESS.md                # living handoff / checklist
└── package.json               # root helper scripts (db + admin passthrough)
```

---

## Phase 1 scope and limitations

- **No sign-up UI.** Accounts are provisioned by an administrator.
- **No content CRUD yet.** Tiles and dashboard cards open placeholders; data models exist for stages/classes.
- **Owner-scoped curriculum.** Shared readability for all authenticated users is deferred.
- **No FCM.** Firebase Cloud Messaging, notifications, and deep links are Phase 2. Variables are documented and reserved.
- **No file storage usage yet.** Supabase Storage is configured but unused in Phase 1.
- **No password reset screen.** Use Supabase Auth emails/dashboard until Phase 2.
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
| Flutter analyze complains about generated l10n | Run `flutter gen-l10n` (or `flutter pub get`) before analyzing. |
