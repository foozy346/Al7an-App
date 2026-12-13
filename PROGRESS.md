# Al7an App — Progress and Handoff

> Living handoff file. Update it after every meaningful step so work can resume after an interruption or be delegated safely.

**Last updated:** 2026-12-13
**Working directory:** `D:\Work\Code\Al7an App`
**Scope:** Phase 1 (Foundation) + Phase 2 (Content admin) + Phase 3 (Mobile hymn library, player, downloads).
**Status:** ✅ Phase 3 is implemented and green on automated checks. Manual device checks for background audio, lock-screen controls and airplane-mode playback remain (§6).

---

## 1. Source material and assumptions

| Item | Status |
| --- | --- |
| Written brief | Present in the task messages. |
| Attachment / full brief | **Not found** in the workspace. |
| Landing-page reference image | `1796998183550_image.png` (1024×1536). |
| Image readable by agent? | No (the model cannot view images). OCR/colour analysis was used. |
| Design palette detected | Navy `#002665` / `#012D78`, cream `#FDF6EC` / `#F3E2CE`, gold `#C9A24A`. |

### Phase 1 assumptions (still in force)

1. The landing page is reconstructed from the written requirements plus OCR/colour analysis of the reference image.
2. Email sign-in means email + password. No sign-up UI.
3. `profiles.role` (`admin` / `user`) is the source of truth.
4. Stages and classes are owner-scoped, matching the strict Phase 1 RLS requirement.
5. FCM is documented but not implemented.
6. Demo accounts are provisioned manually in Supabase; no auth users are seeded in SQL.
7. Tests run against placeholder environment values; real Supabase credentials are supplied by the user.
8. Shared curriculum visibility (all authenticated users) remains deferred.

### Phase 2 assumptions and decisions

1. `occasions.name` is the Arabic display name; `occasions.type` is one of `annual`, `fasting`, `joyful`, `holy_week`, `feast`.
2. Hymn text columns default to empty, but the Zod form requires **title + stage + at least one** non-empty text column. This lets an admin save a draft before all three texts are ready.
3. Deleting a stage that still has hymns is blocked by the FK (`on delete restrict`); the UI shows an Arabic error. Deleting an occasion sets its hymns' `occasion_id` to `null`.
4. Audio is limited to **25 MiB** and `mp3` / `m4a` / `aac` / `wav`. The bucket is private.
5. Any signed-in user may read audio objects; hymn **metadata** is still limited to `is_published = true` for non-admins.
6. Upload progress uses a same-origin XHR route (`POST /api/hymns/audio`) that forwards to Storage under the admin's session. Text mutations use server actions. **No service-role key** is used by the app.
7. Coptic text uses **Noto Sans Coptic** (SIL OFL), downloaded locally. Swapping the font means replacing `admin/public/fonts/NotoSansCoptic-Regular.ttf` and updating the `font-coptic` mapping in `tailwind.config.ts` / `globals.css`.
8. Phase 2 deliberately does **not** add the mobile hymn library/player (Phase 3). No shared types were changed.
9. Admin pages live under `/dashboard/...` behind the existing middleware guard, but every page and mutation also re-checks `profiles.role` on the server.

### Open questions (non-blocking defaults chosen)

1. Should stages/classes become readable by all authenticated users later? Default: yes, in a later phase.
2. Is magic-link sign-in also required? Default: password only.
3. Should published hymns also be readable anonymously for a future public web player? Default: no; signed-in only for now.

---

## 2. Toolchain status

| Tool | Status |
| --- | --- |
| Node.js / npm | Installed (`v26.15.0`, npm `12.2.3`). |
| Git | Installed (`2.56.1.2`, `C:\Program Files\Git\cmd`). |
| Flutter SDK | **Installed and verified**: `3.50.3` stable at `D:\tools\flutter`. Bundled Dart `3.14.3`. |
| Flutter dependency | `material_ui 1.13.0` (Flutter 3.47+ moved Material out of `package:flutter/material.dart`). |
| Supabase CLI / Docker | Supabase CLI installed as root `devDependency` (`npx supabase`); Docker/WSL unavailable. |
| Supabase MCP | ✅ Connected to the hosted project with OAuth (`opencode mcp list` → `✓ supabase connected`). |
| Agent skills | ✅ `supabase` and `supabase-postgres-best-practices` installed under `.agents/skills/` (pinned in `skills-lock.json`). |
| pgTAP runner | Fallback: PGlite + `@electric-sql/pglite-pgtap` via `npm run db:test`. Includes a Storage shim. |
| Tesseract OCR | Installed at `C:\Program Files\Tesseract-OCR`; Arabic data in `D:\tools\tessdata`. |

> On this machine, prepend `C:\Program Files\Git\cmd` to `PATH` before running Flutter commands, otherwise the SDK cannot determine its engine version.

### Live Supabase project (configured 2026-12-12)

| Item | Value |
| --- | --- |
| Project URL | `https://ondqyrxciainmkflgvsn.supabase.co` |
| Migrations | 10 applied through `20261212102230_phase3_library_access.sql` (same SQL as the repo file, comment-only difference) |
| Tables | `profiles`, `stages`, `classes`, `occasions`, `hymns` (RLS on) |
| Storage | private `hymn-audio` bucket, 25 MiB, audio MIME allowlist |
| Public env | `mobile/.env` + `admin/.env.local` hold the URL and publishable key (both ignored by Git) |
| MCP | `supabase` remote server authenticated and connected |
| Not stored locally | service-role key and database password (not needed by either client; add them from the dashboard only if CLI admin work requires them) |

---

## 3. Work checklist

### Root / monorepo

- [x] Create `/mobile`, `/admin`, `/supabase` structure.
- [x] Root `.gitignore` (ignores every `.env*` file, build output and `node_modules`).
- [x] Root `.env.example` with all environment variables.
- [x] Root `package.json` helper scripts (`db:test`, `mobile:*`, `admin:*`).
- [x] Root `README.md` with setup, env vars, test commands and scope notes.
- [x] `git init` + baseline commit (`5415ff1 chore: baseline Phase 1 foundation`).

### Supabase

- [x] `supabase/config.toml`.
- [x] Migration: enum `account_type`, `profiles`, `stages`, `classes`, indexes, `updated_at` triggers.
- [x] Migration: `is_admin()`, `handle_new_user()`, role-escalation guard, email sync.
- [x] Migration: RLS for Phase 1 tables (owner + admin), grants.
- [x] Phase 2 migration: `occasion_type`, `occasions`, `hymns`, indexes, `updated_at` triggers.
- [x] Phase 2 migration: RLS for occasions/hymns (admin full; users read occasions + published hymns only; no user writes).
- [x] Phase 2 migration: private `hymn-audio` bucket (25 MiB, audio MIME allowlist, admin write/delete, authenticated read).
- [x] Security hardening migration: pin `search_path`, revoke RPC access from trigger helpers, keep `is_admin()` callable by `authenticated`.
- [x] Privilege hardening migration: `anon` has no table grants; `authenticated` keeps content CRUD.
- [x] RLS initplan migration: policies wrap `auth.uid()` / `is_admin()` in scalar subqueries.
- [x] Phase 3 migration: let `authenticated` read every stage for library filters; writes stay owner/admin-scoped; published-hymn indexes preserved.
- [x] pgTAP suite: 29 Phase 1 + 35 Phase 2 + 15 Phase 3 assertions (79 total).
- [x] PGlite runner `supabase/tests/run-pgtap.mjs` (with Storage shim) for Docker-less test execution.
- [x] `supabase/seed.sql` placeholder + docs.
- [x] **DB tests pass** via `npm run db:test` (79/79).
- [x] Apply all 10 migrations to the hosted project through the Supabase MCP.
- [x] Populate the ignored public env files for mobile and admin with the live URL + publishable key.
- [x] Authenticate the Supabase MCP server and install the Supabase agent skills.
- [x] Verify the live project: tables and RLS exist, bucket settings match, advisors are clean apart from the intentional `is_admin()` warning, anonymous REST reads are denied.
- [ ] Re-run with a real Supabase CLI/Docker stack (`supabase test db`) when available.
- [ ] Run the authenticated live smoke test in §6 (needs an admin account and a browser session).

### Mobile (Flutter)

- [x] Platform scaffolding generated (`android`, `ios`, `web`) under `mobile/`.
- [x] Supabase config + `.env` loading, with friendly Arabic setup screen on missing keys.
- [x] Auth repository/controller with role-aware routing.
- [x] Arabic RTL localization files (`app_ar.arb`, `app_en.arb`) and generated l10n.
- [x] Light/dark Material 3 theme with Tajawal Arabic font.
- [x] Sign-in screen with Arabic validation and error messages.
- [x] User home: header, status badge, 8-tile menu, bottom navigation.
- [x] Admin home screen and session restoration.
- [x] Placeholder screens for the seven remaining tiles; the hymns tile now opens the Phase 3 library.
- [x] Arabic app names for Android, iOS and web; cream/navy web manifest.
- [x] Dev preview entrypoint `tool/preview.dart` (fake auth, no Supabase needed).
- [x] Flutter formatter/analyzer clean.
- [x] Widget tests: admin routing, user routing, home content/navigation, dark mode, sign-out.
- [x] **Flutter tests pass** (12/12) and web release build succeeds.
- [x] Phase 2 regression re-run: no mobile changes, all checks still green.

#### Phase 3 mobile library, reader, audio and downloads

- [x] Phase 3 `stages` read policy for `authenticated`; pgTAP `003_library_access.test.sql` (15 assertions) added and applied live.
- [x] Domain models (`Hymn`, `HymnStage`, `HymnOccasion`, `HymnCatalog`, `HymnDownload`) and Drift cache tables with generated code.
- [x] Remote catalogue fetch (published hymns only), repository online/cache/offline merge, stale download cleanup, settings persistence.
- [x] Library UI: Arabic RTL light/dark, stage/occasion filters, diacritic-insensitive search, connectivity badge, loading/empty/no-results/error states, pull-to-refresh.
- [x] Reader: Coptic/transliteration/Arabic columns (wide columns, narrow tabs), show/hide toggles, persisted font size 14–36, bundled Noto Sans Coptic, deep-link loader and not-found state.
- [x] Audio: `HymnPlaybackEngine` abstraction, `just_audio` + `audio_service` handler, play/pause/seek, 0.75x/1x/1.25x, loop off/whole/segment with validated bounds, local-first resolver, Android foreground service + iOS background mode configuration.
- [x] Downloads: single hymn, filtered list, whole stage/occasion, progress/cancel/retry, app documents directory + Drift rows, platform-neutral storage abstraction (web hides downloads).
- [x] Downloads screen with per-file sizes, total used space, per-hymn delete and delete-all confirmation.
- [x] Tests: audio controller (13), resolver (4), player card (3), download manager (7), storage screen (3), plus repository/library/reader suites.
- [x] Formatter, analyzer, full `flutter test` and web release build green.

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
- [x] **Admin tests pass** (originally 8/8) and production build succeeds.

#### Phase 2 content admin

- [x] Server-side admin guard (`getAdminContext` / `requireAdminPage`); middleware remains UX only.
- [x] Zod schemas for stages, classes, occasions, hymns, publish toggle, filters.
- [x] Server actions for every mutation with Arabic success/error messages.
- [x] CRUD pages for stages, classes, occasions and hymns.
- [x] Delete confirmation dialog naming the affected item.
- [x] Hymn list: title search, stage + occasion filters, publish/unpublish toggle, pagination (10/page).
- [x] Hymn editor: three columns (Coptic + transliteration LTR, Arabic RTL), `font-coptic` mapping.
- [x] Audio upload with progress, in-page preview, replace/remove; stores object path in `audio_path`.
- [x] Admin-checked upload endpoint `POST /api/hymns/audio` with extension/size validation.
- [x] Old audio object removed when replaced/removed on save; audio removed when hymn is deleted.
- [x] Noto Sans Coptic (OFL) font added locally with license file.
- [x] Vitest: validation schemas, hymn filters, server-action authorization, hymn form + audio states.
- [x] **Phase 2 admin checks pass**: format, lint, 32 tests, production build.

### Final verification

- [x] `npm run db:test`
- [x] `dart format --set-exit-if-changed .`
- [x] `flutter analyze`
- [x] `flutter test`
- [x] `flutter build web --release`
- [x] `npm --prefix admin run format:check`
- [x] `npm --prefix admin run lint`
- [x] `npm --prefix admin run test`
- [x] `npm --prefix admin run build`
- [x] Record full results in the final response and in this file.

#### Phase 3 final verification

- [x] `npm run db:test` — 79/79 pgTAP assertions (`001` 29, `002` 35, `003` 15).
- [x] `dart format --set-exit-if-changed .` — 0 files changed.
- [x] `flutter analyze` — no issues.
- [x] `flutter test` — 62/62 tests across 12 files.
- [x] `flutter build web --release` — succeeded; downloads hidden on web by design.
- [x] `npm --prefix admin run format:check` / `lint` / `test` / `build` — unchanged and green.
- [x] Record the full Phase 3 results table in §4.

### Git commits

| Step | Commit |
| --- | --- |
| Baseline Phase 1 | `5415ff1 chore: baseline Phase 1 foundation` |
| Item 1 — database | `e7cdf08 feat(db): add occasions, hymns, and hymn audio storage` |
| Item 2 — admin dashboard | `a552d23 feat(admin): add Arabic content admin for stages, classes, occasions, and hymns` |
| Item 3 — no mobile changes | Verified: `git diff 5415ff1 -- mobile` is empty. |
| Item 4 — docs | `4d12783 docs: document Phase 2 content admin, storage, tests, and handoff` |
| Live Supabase + tooling | `4fd274d chore: add Supabase skills, CLI, and LF line endings` |
| DB hardening | `bf28d5b feat(db): harden function privileges, anonymous access, and RLS plans` |
| Live setup docs | `da9bf95 docs: record live Supabase setup and Phase 3 readiness` |
| Phase 3 Step 0 — live checks + dev seed | `19dc7e9 chore(dev): verify live project and add guarded dev seed` |
| Phase 3 migration + pgTAP | `8de77ec feat(db): allow authenticated stage reads for the hymn library` |
| Phase 3 item 1 — mobile data layer | `6eb2dda feat(mobile): add hymn catalogue cache, repository and connectivity` |
| Phase 3 item 2 — library UI | `76ca0c1 feat(mobile): add the hymn library with search, filters and offline state` |
| Phase 3 item 3 — reader | `c1730a3 feat(mobile): add the hymn reader with column toggles and saved font size` |
| Phase 3 item 4 — audio | `0d22e39 feat(mobile): add hymn audio playback with speed, looping and background controls` |
| Phase 3 item 5 — downloads + storage | `f77ae40 feat(mobile): add hymn downloads with progress, retry and storage management` |
| Phase 3 follow-up — streaming + web guard | `23f543f fix(mobile): stream downloads and hide them when storage is unsupported` |
| Phase 3 follow-up — migration version | `b063a98 chore(db): align the Phase 3 migration version with the live project` |
| Phase 3 docs — verification + device checklist | `390628b docs: record Phase 3 verification, advisors and manual device checklist` |

---

## 4. Test log

### Final Phase 2 regression — 2026-12-12

| Step | Command | Result |
| --- | --- | --- |
| Supabase RLS | `npm run db:test` | ✅ 64/64 pgTAP assertions (`001` 29/29, `002` 35/35) via PGlite |
| Mobile format | `dart format --set-exit-if-changed .` | ✅ 23 files checked, 0 changed |
| Mobile analyze | `flutter analyze` | ✅ No issues found |
| Mobile tests | `flutter test` | ✅ 12/12 tests passed (2 files) |
| Mobile web build | `flutter build web --release` | ✅ `Built build\web` (exit 0) |
| Admin format | `npm run format:check` | ✅ All matched files use Prettier |
| Admin lint | `npm run lint` | ✅ ESLint clean |
| Admin tests | `npm test` | ✅ 5 files / 32 tests passed |
| Admin build | `npm run build` | ✅ 17 app routes + middleware (Next.js 15.5.29) |
| Live project | Supabase MCP `list_migrations` / `get_issues` | ✅ 9 migrations applied; only the intentional `is_admin()` advisor remains |
| Live API | `curl` with publishable key | ✅ `occasions` / `hymns` return HTTP 401 `42501` for `anon` |

> `flutter build web` emits a non-fatal Wasm dry-run note on stderr. In a PowerShell pipeline with `2>&1` this can look like a tool error; redirecting to a log file confirms `EXITCODE=0`. Use `--no-wasm-dry-run` if the note is distracting.

### Phase 3 final regression — 2026-12-13

| Step | Command | Result |
| --- | --- | --- |
| Supabase RLS | `npm run db:test` | ✅ 79/79 pgTAP assertions (`001` 29, `002` 35, `003` 15) via PGlite |
| Mobile format | `dart format --set-exit-if-changed .` | ✅ 0 files changed |
| Mobile analyze | `flutter analyze` | ✅ No issues found |
| Mobile tests | `flutter test` | ✅ 62/62 tests passed (12 files) |
| Mobile web build | `flutter build web --release` | ✅ `Built build\web` (exit 0) |
| Admin format | `npm run format:check` | ✅ Prettier clean |
| Admin lint | `npm run lint` | ✅ ESLint clean |
| Admin tests | `npm test` | ✅ 32/32 tests passed |
| Admin build | `npm run build` | ✅ Next.js production build |
| Live database | Supabase MCP | ✅ 10 migrations applied; advisors: intentional `is_admin()` SECURITY DEFINER warning, dev-only marker table with RLS and no policy, and leaked-password protection disabled in Auth settings |

Native Android/iOS builds were **not** run: the machine has no Android SDK and iOS needs macOS. Those remain manual checks.

### Phase 1 baseline log (2026-12-11)

| Step | Command | Result |
| --- | --- | --- |
| Supabase RLS | `npm run db:test` | ✅ 29/29 pgTAP assertions passed (PGlite) |
| Mobile format | `dart format --set-exit-if-changed .` | ✅ 22 files checked, 0 changed |
| Mobile analyze | `flutter analyze` | ✅ No issues found |
| Mobile tests | `flutter test` | ✅ 12/12 tests passed (2 files) |
| Mobile web build | `flutter build web --release` | ✅ `Built build\web` |
| Admin format | `npm run format:check` | ✅ All matched files use Prettier |
| Admin lint | `npm run lint` | ✅ ESLint clean |
| Admin tests | `npm test` | ✅ 2 files / 8 tests passed |
| Admin build | `npm run build` | ✅ 6 app routes + middleware |

### pgTAP coverage (79)

- **`001_rls.test.sql` (29):** unauthenticated denial; user isolation for `profiles`, `stages`, `classes`; cross-user update/delete denial; admin read/write/delete/create on Phase 1 tables; admin role changes and demotion; class parent-stage ownership.
- **`002_content_rls.test.sql` (35):** user reads every occasion and only published hymns; user cannot read drafts or insert/update/delete hymns/occasions; user cannot upload/replace/delete audio; user can read audio objects; admin reads drafts, writes occasions/hymns, uploads/reads/replaces/deletes audio; bucket is private, 25 MiB, MP3/WAV MIME allowed; unsupported extension rejected; `anon` has no table privileges while `authenticated` keeps content grants.
- **`003_library_access.test.sql` (15):** authenticated users read every stage for the library filters but cannot insert/update/delete; admin stage writes are unchanged; `anon` has no stage privilege; published-hymn stage/occasion indexes exist.

### Vitest coverage (32)

- Existing auth tests (sign-in redirect, non-admin denial, invalid credentials, profile-load failure, role mapping).
- Content validation: occasion type, sort coercion, empty optional fields → `null`, hymn requires at least one text column, hymn with Arabic-only text, missing title, filter parsing/pagination hrefs.
- Server actions: admin creates an occasion; admin creates a hymn with all three texts + audio; admin publishes; signed-in non-admin and signed-out visitor are rejected before any write; invalid input returns Arabic field errors.
- Hymn form: three labelled text fields with correct `dir`; `font-coptic`; idle audio state; upload progress (`aria-valuenow`, percentage); success → path + preview `<audio>`; unsupported type error; server error; remove clears `audio_path`.

---

## 5. Decisions and notes for the next agent

- Migrations are intentionally split by layer: core schema → auth helpers → RLS → Phase 2 content schema → content RLS → Storage → security hardening → privilege hardening → RLS initplans.
- The hosted project uses the same migration filenames as the repository; the remote `supabase_migrations.schema_migrations` history was reconciled so a future `supabase db push` will not replay them.
- `handle_new_user()` is `security definer`; it sets a transaction-local `al7an.provisioning` flag so the role guard permits trusted admin bootstrap.
- Non-admin users can update their own profile but **cannot** change `role` (guarded twice: trigger + RLS `WITH CHECK`).
- Class inserts additionally require the parent stage to be owned by the caller unless the caller is an admin.
- The Docker-less pgTAP runner shims `auth.users`, `auth.uid()`, `anon`, `authenticated`, and the Storage tables/policies used by the suite. It is **not** a replacement for `supabase test db` in CI.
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
- Admin mutations re-check the role in the server action. Do not move authorization into client components.
- Audio uploads go through the admin's Supabase session; there is deliberately no service-role key in the Next.js app.
- `audio_path` stores an object path (for example `hymns/<uuid>.mp3`), not a public URL. Previews use one-hour signed URLs.
- Hymn form saves text and `audio_path` together. Uploading creates the object immediately; if the admin abandons the form, the object is orphaned until manually removed. Replacing/removing after a successful upload cleans up the previous object on save.
- `anon` table grants were revoked in migration 7. Supabase's default grants would otherwise let unauthenticated requests reach the RLS layer; now they fail at the privilege check.
- RLS policies use `(select auth.uid())` / `(select public.is_admin())` so the functions are evaluated once per statement. Keep that pattern in new policies.
- The remaining security advisor warning is intentional: `public.is_admin()` is `security definer` and executable by `authenticated` because RLS policies call it. It only returns the caller's own admin flag.
- Live keys are only in the ignored `mobile/.env` and `admin/.env.local`. Do not commit them; rotate the publishable key from the dashboard if either file is exposed.
- Phase 3 stores the catalogue and download metadata in Drift; audio files live in the app documents directory under `hymns/`. Playback resolves a completed local download first, then a 3600-second signed Storage URL.
- `DownloadStorage` uses a conditional import (`download_storage_io.dart` / `download_storage_stub.dart`) so the web build compiles; the stub reports downloads unsupported and `HymnDependencies.live` leaves `downloadManager` null on web.
- Segment looping is enforced in `HymnAudioController` by seeking to the segment start when the position reaches the segment end; it does not rely on engine-specific loop points.
- `HymnAudioService` uses `audio_service` on Android/iOS and plain `just_audio` elsewhere. If platform player startup fails, `audioController` stays null and the reader/library still work.
- Reader settings (`font size`, hidden columns) are persisted through `HymnRepository.readSetting` / `writeSetting`; the bundled Noto Sans Coptic font (OFL) is used for the Coptic column.
- Package versions pinned for Phase 3: `drift ^2.36.0`, `drift_flutter ^0.3.1`, `path_provider ^2.1.6`, `just_audio ^0.10.6`, `audio_service ^0.18.19`, `audio_session ^0.2.4`, `connectivity_plus ^7.3.2`, `http ^1.7.0`, `collection ^1.19.1`.

---

## 6. Unverified items and manual smoke-test checklist

The hosted project exists, and its schema, migration history, RLS configuration, bucket settings, public API, and anonymous denial were verified through the Supabase MCP and REST. Dev accounts now exist (`admin@al7an.test` / `user@al7an.test`), but the model still cannot complete an interactive browser or device session. The following need a human run:

1. Real `storage.objects` policy behavior for authenticated reads (bucket settings and policies are verified; upload/read/replace/delete with a real JWT are not).
2. Real audio upload, 25 MiB enforcement, MIME allowlist enforcement, replace and delete.
3. Real signed-URL generation and in-page `<audio>` playback.
4. Real Postgres RLS for the `authenticated` role matrix (pgTAP ran on PGlite; authenticated reads were also verified on the hosted API in Step 0).
5. Real admin sign-in/session cookies and server-action authentication.
6. XHR upload progress against the live endpoint (Vitest uses a fake XHR).
7. Cross-browser rendering of Noto Sans Coptic and the RTL/LTR three-column editor.

Do **not** mark these as passed until the checklist below is run.

### Manual smoke-test checklist (live Supabase)

1. The ten migrations are already applied. Confirm with `supabase migration list` or the SQL editor; do **not** re-run them.
2. In **Storage**, confirm `hymn-audio` is **private**, 25 MiB, and lists the audio MIME types (already verified through SQL).
3. Create/promote the demo admin (`admin@al7an.test`) and a normal user (`user@al7an.test`).
4. Sign in to the admin dashboard as the admin and confirm `/dashboard` loads counts.
5. Create a stage, a class under it, and an occasion. Edit each once; verify Arabic success messages.
6. Try deleting a stage that has a hymn → expect a clear Arabic error (FK restrict).
7. Create a hymn with Coptic, transliteration and Arabic text. Confirm LTR/RTL directions and the Coptic font.
8. Upload a valid MP3 → watch progress reach 100%, then play the preview.
9. Try uploading a `.txt` file and a file over 25 MiB → expect Arabic errors and no object created.
10. Replace the audio, save, reopen the editor → new audio plays; old object is gone from Storage.
11. Remove the audio, save → `audio_path` is empty and the object is removed.
12. Publish the hymn; confirm the list shows “منشور” and the toggle hides it again.
13. Search by title, filter by stage and occasion, and paginate with more than 10 hymns.
14. Delete a hymn → row and audio object are both removed after confirmation.
15. Sign in to the **mobile app** as the normal user → open the hymns tile and confirm the published hymns, filters, reader, player and downloads.
16. With the normal user's JWT (for example via `supabase-js`), confirm: can read occasions, can read published hymns, cannot read a draft, cannot insert/update/delete, can read audio, cannot upload/replace/delete audio.
17. Confirm a signed-out visitor can read nothing from `occasions`, `hymns` or `hymn-audio`.
18. Confirm the deleted/replaced audio paths no longer resolve and that signed URLs expire after one hour.

---

## 7. Handoff summary

- **Phase 1 + 2 + 3 are complete in code**: schema, RLS, private Storage, admin CRUD, hymn editor, upload flow, mobile library, reader, player, downloads and storage management.
- **Hosted Supabase is configured**: 10 migrations applied, private bucket created, dev content seeded, public env files populated, MCP authenticated, and anonymous table access denied. Advisors show only the intentional `is_admin()` SECURITY DEFINER warning, the dev-only `al7an_dev_marker` table (RLS with no policy), and leaked-password protection left off for the dev project.
- **Automated checks are green** (see §4). Native Android/iOS builds and real device playback remain manual (§9).
- **Before release**, run the live smoke-test checklist in §6, the device checklist in §9, and `supabase test db` on a Docker-capable machine.
- Natural next work: broader curriculum visibility, FCM notifications, password reset, and CI with a real Supabase stack.

---

## 8. Phase 3 readiness

### Step 0 — environment verification (completed 2026-12-12)

Assumptions recorded before Phase 3 code:

1. `ondqyrxciainmkflgvsn` is the **development** project for this app: it was created for Al7an, had zero auth users/content rows at the start, and holds no production data.
2. Phase 3 widens only **read** access to `stages` (id + Arabic/English names + description/sort/active) for `authenticated`. Owner/admin write policies stay unchanged, and `classes` stay owner-scoped.
3. The dev seed is opt-in and removable. It is not referenced by `config.toml`, `seed.sql`, or any migration, and refuses to run unless `public.al7an_dev_marker` exists with `note = 'development'`.
4. Drift caches the catalogue and stores download metadata; audio files live in the app documents directory.
5. Real lock-screen/background audio, audio focus, and airplane-mode playback cannot be verified on this machine and remain in the manual device checklist (§9).

Deliverables added:

- `supabase/seed/dev-marker.sql` — creates/removes the development marker table.
- `supabase/seed/seed.dev.sql` — fixed-id dev users (`admin@al7an.test`, `user@al7an.test`; password `Al7anDev!2026`), 2 stages, 2 occasions, 3 published hymns; safe to re-run.
- `supabase/seed/seed.dev.down.sql` — removes only the seeded rows.
- `supabase/seed/upload-dev-audio.mjs` + `supabase/seed/audio/*.wav` — uploads the three tiny seed recordings through the admin session (never prints tokens).
- `public.al7an_dev_marker` was created on the hosted development database through the MCP and the seed was applied there.

Live verification results (real password sign-ins, publishable key only):

| Check | Result |
| --- | --- |
| Dev sign-in (admin + user) | ✅ both `200`, JWT returned |
| `profiles` select | ✅ admin sees both profiles; user sees only their own |
| `stages` select | ✅ admin sees 2; **user sees 0 before the Phase 3 read policy** |
| `occasions` select | ✅ user sees 2 |
| `hymns` select | ✅ user sees exactly the 3 published rows; admin sees all |
| User insert hymn | ✅ denied (`403`) |
| User update hymn | ✅ `200` with 0 rows |
| Admin insert + cleanup draft hymn | ✅ `201` then `204` |
| User signed URL for `seed/hymn-1.wav` | ✅ `200`, URL returned |
| Download signed URL without auth | ✅ `200`, 19,244 bytes |
| User list storage objects | ✅ `200`, 3 seed objects |
| User Storage upload | ✅ denied |
| Advisors | ✅ only the intentional `is_admin()` SECURITY DEFINER notice |
| Seed re-run | ✅ idempotent (`2` users, `2` profiles, `2` stages, `2` occasions, `3` hymns) |

Root cause found while seeding: GoTrue scans `confirmation_token` and friends into Go strings, so manually-inserted `auth.users` rows must store `''` rather than `NULL`. The seed now does this, and its ON CONFLICT branch repairs those columns on re-run.

### Ready now

- Hosted project URL + publishable key are in the ignored `mobile/.env`; `AppConfig` reads them through `flutter_dotenv` and passes the key to `Supabase.initialize` as `publishableKey`.
- Admin URL + publishable key are in the ignored `admin/.env.local`.
- `hymns` already has `title`, `stage_id`, `occasion_id`, three text columns, `audio_path`, `sort_order`, `is_published`, and indexes for listing.
- RLS lets any signed-in user read published hymns and read objects in the private `hymn-audio` bucket; drafts stay admin-only.
- The admin editor can create the content Phase 3 will consume, and the Supabase MCP is available for live inspection.
- Supabase agent skills and Postgres best-practice references are installed in the repo for future database work.

### Before Phase 3 implementation (completed)

1. ✅ Dev accounts now exist through `supabase/seed/seed.dev.sql`; both sign-ins were verified against the hosted API.
2. ✅ Authenticated smoke test was run through REST with real JWTs (see the Step 0 table above). Browser-only checks remain manual.
3. ✅ Decision: add a read-only `stages` policy for `authenticated` (Phase 3 migration) and keep writes owner/admin-scoped.
4. ✅ Mobile dependencies are pinned in `mobile/pubspec.yaml` (`supabase_flutter` is still `any`; the lockfile resolves `2.18.5`).
5. ✅ Phase 3 implements an explicit `is_published` query plus Drift caching.

### Delivered in Phase 3

- Mobile hymn list with search/filter, reader, player, audio streaming, downloads and offline playback.
- Anonymous/public hymn access is still out of scope. The mobile app requires sign-in today.
- No new service-role usage in the clients.

---

## 9. Manual device checklist (not verifiable on this machine)

The machine used for Phase 3 has no Android SDK, no iOS/macOS toolchain and no attached device, so the following were **not** run. Do not mark them as passed until they are exercised on a real device.

1. **Background playback (Android):** start a hymn, press Home; audio continues and the foreground-service notification shows the hymn. Repeat with the screen locked.
2. **Lock-screen controls (Android):** from the lock screen, play/pause and seek; the notification artwork/title update and media buttons on a headset work.
3. **Background playback (iOS):** start a hymn, background the app and lock the screen; audio continues with the Now Playing card.
4. **Control Center / lock screen (iOS):** play/pause and scrub from Control Center.
5. **Audio focus:** an incoming call or another media app pauses/ducks playback correctly, and audio resumes after the interruption.
6. **Airplane mode with downloads:** download a hymn, enable airplane mode, force-stop and relaunch the app, then play the downloaded hymn. It must resolve the local file without a signed URL.
7. **Expired signed URL offline:** leave a non-downloaded hymn open beyond the 3600-second signed-URL lifetime while offline; playback should show the Arabic error instead of hanging.
8. **Download lifecycle on-device:** start a whole-stage download, cancel midway, retry, and confirm partial files are removed; check the storage screen sizes and delete-all.
9. **Notifications permission (Android 13+):** deny and later grant `POST_NOTIFICATIONS`; confirm playback still works and the media notification appears only when granted.
10. **Native builds:** `flutter build apk` / `flutter build appbundle` on an Android SDK machine and `flutter build ios` on macOS.
