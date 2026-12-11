# Al7an App — Phase 1 Progress

> Living handoff file. Update it after every meaningful step so work can resume after an interruption or be delegated safely.

**Last updated:** 2026-12-11
**Working directory:** `D:\Work\Code\Al7an App`
**Scope:** Phase 1 (Foundation) — complete and verified.
**Status:** ✅ All Phase 1 deliverables implemented; all available checks green.

---

## 1. Source material and assumptions

| Item | Status |
| --- | --- |
| Written brief | Present in the task message. |
| Attachment / full brief | **Not found** in the workspace. |
| Landing-page reference image | `1796998183550_image.png` (1024×1536) added by the user. |
| Image readable by agent? | No (the model cannot view images). OCR/colour analysis was used. |
| Design palette detected | Navy `#002665` / `#012D78`, cream `#FDF6EC` / `#F3E2CE`, gold `#C9A24A`. |

### Assumptions in force

1. The landing page is reconstructed from the written requirements plus OCR/colour analysis of the reference image.
2. Email sign-in means email + password. No sign-up UI in Phase 1.
3. `profiles.role` (`admin` / `user`) is the source of truth.
4. Stages and classes are owner-scoped in Phase 1, matching the strict RLS requirement.
5. Admin dashboard is an auth + stats shell; CRUD screens are Phase 2.
6. FCM is documented for Phase 2 but not implemented in Phase 1.
7. Demo accounts are provisioned manually in Supabase; no auth users are seeded in SQL.
8. Tests run against placeholder environment values; real Supabase credentials are supplied by the user.

### Open questions (non-blocking defaults chosen)

1. Should stages/classes become readable by all authenticated users later? Default: yes, in a later phase.
2. Is magic-link sign-in also required? Default: password only.

---

## 2. Toolchain status

| Tool | Status |
| --- | --- |
| Node.js / npm | Installed (`v26.15.0`, npm `12.2.3`). |
| Git | Installed (`2.56.1.2`, `C:\Program Files\Git\cmd`). |
| Flutter SDK | **Installed and verified**: `3.50.3` stable at `D:\tools\flutter` (archive SHA-256 matched the official hash). Bundled Dart `3.14.3`. |
| Flutter dependency | `material_ui 1.13.0` (Flutter 3.47+ moved Material out of `package:flutter/material.dart`). |
| Supabase CLI / Docker | Not installed; Docker/WSL unavailable. |
| pgTAP runner | Fallback: PGlite + `@electric-sql/pglite-pgtap` via `npm run db:test`. |
| Tesseract OCR | Installed at `C:\Program Files\Tesseract-OCR`; Arabic data in `D:\tools\tessdata`. |

> On this machine, prepend `C:\Program Files\Git\cmd` to `PATH` before running Flutter commands, otherwise the SDK cannot determine its engine version.

---

## 3. Work checklist

### Root / monorepo

- [x] Create `/mobile`, `/admin`, `/supabase` structure.
- [x] Root `.gitignore`.
- [x] Root `.env.example` with all environment variables.
- [x] Root `package.json` helper scripts (`db:test`, `mobile:*`, `admin:*`).
- [x] Root `README.md` with setup, env vars, test commands and Phase 1 notes.
- [ ] Optional `git init` and initial commit (not done; files are on disk only).

### Supabase

- [x] `supabase/config.toml`.
- [x] Migration: enum `account_type`, `profiles`, `stages`, `classes`, indexes, `updated_at` triggers.
- [x] Migration: `is_admin()`, `handle_new_user()`, role-escalation guard, email sync.
- [x] Migration: RLS for all three tables (owner + admin), grants.
- [x] pgTAP suite: 29 assertions covering user isolation, admin full access, role escalation.
- [x] PGlite runner `supabase/tests/run-pgtap.mjs` for Docker-less test execution.
- [x] `supabase/seed.sql` placeholder + docs.
- [x] **DB tests pass** via `npm run db:test` (29/29).
- [ ] Re-run with real Supabase CLI (`supabase test db`) when Docker is available.

### Mobile (Flutter)

- [x] Platform scaffolding generated (`android`, `ios`, `web`) under `mobile/`.
- [x] Supabase config + `.env` loading, with friendly Arabic setup screen on missing keys.
- [x] Auth repository/controller with role-aware routing.
- [x] Arabic RTL localization files (`app_ar.arb`, `app_en.arb`) and generated l10n.
- [x] Light/dark Material 3 theme with Tajawal Arabic font.
- [x] Sign-in screen with Arabic validation and error messages.
- [x] User home: header, status badge, 8-tile menu, bottom navigation.
- [x] Admin home screen and session restoration.
- [x] Placeholder screen for all 8 tiles.
- [x] Arabic app names for Android, iOS and web; cream/navy web manifest.
- [x] Dev preview entrypoint `tool/preview.dart` (fake auth, no Supabase needed).
- [x] Flutter formatter/analyzer clean.
- [x] Widget tests: admin routing, user routing, home content/navigation, dark mode, sign-out.
- [x] **Flutter tests pass** (12/12) and web release build succeeds.

### Admin (Next.js)

- [x] Next.js 15.5 + React 19 + TypeScript + Tailwind 3 app.
- [x] Supabase browser/server clients + session middleware.
- [x] Arabic RTL layout, Tajawal font, light/dark-friendly styling.
- [x] Sign-in form with role redirects (`admin` → `/dashboard`, `user` → `/no-access`).
- [x] Protected dashboard with stats, role badge and sign-out.
- [x] Not-found and error pages.
- [x] Vitest + Testing Library setup.
- [x] Tests: admin sign-in redirect, non-admin denial, profile/role helpers, error path.
- [x] Prettier/ESLint clean.
- [x] **Admin tests pass** (8/8) and production build succeeds.

### Final verification

- [x] `dart format --set-exit-if-changed .`
- [x] `flutter analyze`
- [x] `flutter test`
- [x] `flutter build web --release`
- [x] `npm run db:test`
- [x] `npm --prefix admin run format:check`
- [x] `npm --prefix admin run lint`
- [x] `npm --prefix admin run test`
- [x] `npm --prefix admin run build`
- [x] Record full results in final response and in this file.

---

## 4. Test log

| Date | Step | Command | Result |
| --- | --- | --- | --- |
| 2026-12-11 | Supabase RLS | `npm run db:test` | ✅ 29/29 pgTAP assertions passed (PGlite) |
| 2026-12-11 | Mobile format | `dart format --set-exit-if-changed .` | ✅ 22 files checked, 0 changed |
| 2026-12-11 | Mobile analyze | `flutter analyze` | ✅ No issues found |
| 2026-12-11 | Mobile tests | `flutter test` | ✅ 12/12 tests passed (2 files) |
| 2026-12-11 | Mobile web build | `flutter build web --release` | ✅ `Built build\web` |
| 2026-12-11 | Admin format | `npm run format:check` | ✅ All matched files use Prettier |
| 2026-12-11 | Admin lint | `npm run lint` | ✅ ESLint clean |
| 2026-12-11 | Admin tests | `npm test` | ✅ 2 files / 8 tests passed |
| 2026-12-11 | Admin build | `npm run build` | ✅ 6 app routes + middleware, static/dynamic split |

### Flutter test breakdown (12)

- Sign-in screen shown when no session.
- Admin sign-in routes to the admin home.
- Regular user sign-in routes to the home screen.
- Existing admin session restores to admin home.
- Existing user session restores to user home.
- Invalid credentials stay on sign-in with an error.
- Sign-out from admin home returns to sign-in.
- Home shows header, status badge, eight tiles and bottom navigation.
- Home is Arabic, RTL and supports dark mode.
- Account placeholder shows the signed-in user and sign-out.
- A tile opens its placeholder screen.

### pgTAP coverage (29)

User isolation for `profiles`, `stages`, `classes`; cross-user update/delete denial; admin read/update/delete/create on all tables; admin role changes and demotion. Full list is printed by `npm run db:test`.

---

## 5. Decisions and notes for the next agent

- Migrations are intentionally split into schema → auth helpers → RLS so each layer is reviewable.
- `handle_new_user()` is `security definer`; it sets a transaction-local `al7an.provisioning` flag so the role guard permits a trusted admin bootstrap.
- Non-admin users can update their own profile but **cannot** change `role` (guarded twice: trigger + RLS `WITH CHECK`).
- Class inserts additionally require the parent stage to be owned by the caller unless the caller is an admin.
- The Docker-less pgTAP runner shims only `auth.users`, `auth.uid()`, `anon` and `authenticated`. It is not a replacement for `supabase test db` in CI.
- Flutter 3.50 deprecates `package:flutter/material.dart`; all app/test imports use `package:material_ui/material_ui.dart`.
- `Supabase.initialize` uses `publishableKey` (mapped from `SUPABASE_ANON_KEY`); `anonKey` is deprecated.
- `mobile/.env` is a declared Flutter asset. Create it (even empty) before building; `--dart-define` values take precedence.
- To promote an existing account, use transaction-local provisioning:
  ```sql
  begin;
  select set_config('al7an.provisioning', 'on', true);
  update public.profiles set role = 'admin' where email = 'admin@al7an.test';
  commit;
  ```
- The reference image is 1024×1536, portrait. Colour sampling suggests a navy hero/header, cream body, and rounded cards. OCR is unreliable because of the stylised Arabic type; use the visible requirements as the source of truth.
- Remaining Phase 2 items: real CRUD screens, shared curriculum visibility, FCM push notifications, broader admin analytics, CI with Docker/Supabase CLI.
