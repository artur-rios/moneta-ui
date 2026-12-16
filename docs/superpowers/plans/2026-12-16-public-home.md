# Public Home Page Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `/` serves a static institutional home page in Portuguese and English with a Sign in button; the app's signed-in home moves to `/home`.

**Architecture:** A Dart tool generates `static-pages/home.{en,pt-br}.html`, `home.css` and `home.js` from the app's ARB files after `flutter build web`; nginx serves them at `/` by `?lang=` or `Accept-Language`; the app routes signed-in visitors to `/home` and sends signed-out ones to the public page with a full load.

**Tech Stack:** Flutter 3.50.1 (web), Dart, go_router, Riverpod, nginx-unprivileged, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-16-public-home-design.md` (this repository).

## Global Constraints

- Tests named as the repository does: `test('given …, when …, then …', …)`.
- Every user-facing string in the app from `l10n/` (keys in `app_en.arb` and `app_pt.arb`); generated `lib/app/l10n` committed (`flutter gen-l10n`), since `ci/analyze-and-test.sh` fails on a diff.
- `dart format` clean over `lib test integration_test test_driver tool`; `flutter analyze` clean.
- No new dependency; the Content Security Policy in `docker/nginx.conf` unchanged.
- The page loads nothing from another site; no font is fetched (system font stack).
- Commits lowercase Conventional Commits, ≤ 50-char subject, body says why, authored as the owner through the environment variables, no trailers.
- Branch `feature/public-home` from `develop`; one pull request into `develop`; CHANGELOG entry under `[Unreleased]`.

## Review Focus

1. A browser whose stored session expired: `/` must not bounce forever between `/` and `/home`.
2. `Accept-Language` lists where the first language is neither `pt` nor `en` (`es, pt-BR`, `de`), and `?lang=` values other than `en`/`pt-br`.
3. A storage error (localStorage refused) in `home.js`: the page stays, no exception breaks it.
4. `/index.html` requested directly, and app deep links (`/checkout/x`, `/sign-in`) still served the app shell with the full headers.
5. A key present in `app_en.arb` but missing from `app_pt.arb`: the generator refuses, naming it.

---

### Task 1: The requirement in moneta-docs

**Files:**
- Modify: `~/repositories/moneta-docs/docs/requirements/Operations & Infrastructure Document.md` (IR table after IR-27; traceability table near the "Rate limits and the checkout's content security policy" row)
- Modify: `~/repositories/moneta-docs/README.md` (status note: IR-28 delivered outside the milestones)

- [ ] **Step 1:** Branch `feature/public-home` from `develop` in moneta-docs; add IR-28 with the spec's wording ("`moneta-ui`'s web build shall serve, at `/`, a public home page generated at build time as static HTML, in Portuguese (Brazil) and English, from the app's own translations: what Moneta is and for whom, how a seller starts, that sellers join by invitation and pay nothing in the first version, and links to sign in and to the documentation. A browser signed in to the app is taken to the app's home, at `/home`.") and a traceability row "Public home page | IR-16, IR-17, IR-28".
- [ ] **Step 2:** Check: `grep -n "IR-28" "docs/requirements/Operations & Infrastructure Document.md" README.md` shows the requirement, its row and the README note; `python3 -m unittest discover -s scripts -p "test_*.py"` passes.
- [ ] **Step 3:** Commit `docs: require a public home page in moneta-ui`, push, open the pull request into `develop`; merge once `build` is green and the owner has approved merging.

### Task 2: An expired stored session is forgotten at startup

**Files:**
- Modify: `lib/main.dart`, `lib/shared/session/session.dart` (or `session_controller.dart`)
- Test: `test/shared/session/session_store_test.dart` (new, or the existing session test file)

**Interfaces:**
- Produces: `Future<Session?> restoreSession(SessionStore store, DateTime now)`: the stored session, or null after `store.clear()` when it is expired (`Session.isExpiredAt(now)`).

- [ ] **Step 1: Failing tests:** `given an expired stored session, when restored, then it is cleared and none is returned`; `given a live stored session, when restored, then it is kept and returned` (an in-memory `SessionStore` fake recording `clear`).
- [ ] **Step 2:** `flutter test test/shared/session` → FAIL (`restoreSession` undefined).
- [ ] **Step 3:** Implement `restoreSession`; `main` uses it with `DateTime.now()`.
- [ ] **Step 4:** `flutter test test/shared/session` → PASS.
- [ ] **Step 5:** Commit `fix: forget an expired session at startup`.

### Task 3: The app's home moves to `/home`

**Files:**
- Modify: `lib/app/router.dart`, `lib/app/home_screen.dart`, `lib/app/not_found_screen.dart`, `lib/features/team/presentation/team_screen.dart`, `integration_test/app_test.dart`, `l10n/app_en.arb`, `l10n/app_pt.arb`, `lib/app/l10n/*` (generated)
- Create: `lib/app/public_home.dart`
- Test: `test/app/router_test.dart`, `test/app/home_screen_test.dart` (new), `test/app/not_found_screen_test.dart` (new)

**Interfaces:**
- Produces: `const homePath = '/home';` in `router.dart`; `void openPublicHome(WidgetRef ref)` in `lib/app/public_home.dart`, which calls `ref.read(leaveProvider)(Uri.base.resolve('/'))` (the existing seam in `lib/shared/leave.dart`).
- `redirectFor(Session? session, Uri uri)`: `/home` signed out → `null` here (the screen itself opens the public page, since a full load is not a route); `/` signed in → `homePath`; `/sign-in` signed in with no `from` → `sellerInvitationsPath` for the platform admin, else `homePath`; `/platform*` for a member → `homePath`.

- [ ] **Step 1: Failing tests** in `router_test.dart`: `given a signed-in member, when / is opened, then the home page at /home opens`; `given a member signing in, when no page was asked for, then /home opens` (replaces the `'/'` expectation); `given a member, when a platform page is opened, then /home opens`. In `home_screen_test.dart`: `given nobody signed in, when /home is opened, then the public page is loaded` (override `leaveProvider`, expect `Uri.base.resolve('/')`); `given a signed-in member, when Sign out is pressed, then the session is forgotten and the public page is loaded`. In `not_found_screen_test.dart`: signed out → public page loaded; signed in → `/home`.
- [ ] **Step 2:** `flutter test test/app` → FAIL.
- [ ] **Step 3:** Implement: routes `/` (a builder that, signed out, calls `openPublicHome` after the first frame and shows an empty `Scaffold`; signed in, the redirect sends it to `/home`) and `/home` → `HomeScreen`; `HomeScreen` drops its signed-out branch, opens the public page when signed out, and gains a `signOut` key `TextButton` ("Sign out" / "Sair", new key `signOut` in both ARB files) that awaits `sessionProvider.notifier.signOut()` then `openPublicHome`; not-found button and team-leave go to `/home` (not-found signed out → `openPublicHome`). `flutter gen-l10n`.
- [ ] **Step 4:** `flutter test` (whole suite) → PASS; `flutter analyze` clean.
- [ ] **Step 5:** Integration journey in `integration_test/app_test.dart`: override `leaveProvider` with a recorder and expect the public page's address after "Go to the home page", instead of "Payments for small sellers". Run `ci-check integration .` → PASS.
- [ ] **Step 6:** Commit `feat: move the app's home to /home`.

### Task 4: The page's words

**Files:**
- Modify: `l10n/app_en.arb`, `l10n/app_pt.arb`, `lib/app/l10n/*` (generated), `web/index.html` (meta description)

**Interfaces:**
- Produces ARB keys (each with an `@` description), read by Task 5: `publicHomeDocumentation`, `publicHomeReadDocs`, `publicHomeSellersTitle`, `publicHomeSellersBody`, `publicHomeCustomersTitle`, `publicHomeCustomersBody`, `publicHomeDevelopersTitle`, `publicHomeDevelopersBody`, `publicHomeHowTitle`, `publicHomeStep1Title`, `publicHomeStep1Body`, `publicHomeStep2Title`, `publicHomeStep2Body`, `publicHomeStep3Title`, `publicHomeStep3Body`, `publicHomeAccessTitle`, `publicHomeAccessBody`, `publicHomeFooter` (plain text, "© Artur Rios"), `publicHomeSkipLink`, `publicHomeLanguage`. The Sign in button reuses the existing `signIn`. `homeIntro` reworded to the first release ("Card payments, subscriptions and receipts, through your own Stripe account." and its Portuguese); `web/index.html`'s description to match.

- [ ] **Step 1:** Write the keys in both files; `flutter gen-l10n`; `git diff --stat lib/app/l10n` shows the regenerated classes.
- [ ] **Step 2:** `flutter analyze` clean, `flutter test` PASS (the words are exercised by Task 5's tests).
- [ ] **Step 3:** Commit `feat: write the public home page's words`.

### Task 5: The generator

**Files:**
- Create: `tool/build_static_pages.dart`, `tool/src/static_pages.dart`, `tool/static_pages/home.js`, `tool/static_pages/home.css`
- Test: `test/tool/static_pages_test.dart`

**Interfaces:**
- Produces in `tool/src/static_pages.dart`:
  - `const staticPagesFolder = 'static-pages';`
  - `const sessionStorageEntry = 'FlutterSecureStorage.moneta.session';` and `const languageStorageEntry = 'moneta.language';` (the names `home.js` reads; tests pin them to `SecureSessionStore`'s key with flutter_secure_storage's default `publicKey` `FlutterSecureStorage`, and to `languageKey`).
  - `Map<String, String> buildHomePages({required Map<String, Object?> english, required Map<String, Object?> portuguese, required String docsUrl})` → `{'home.en.html': …, 'home.pt-br.html': …}`; throws `ArgumentError` naming any `publicHome*`, `appTitle`, `tagline`, `homeIntro` or `signIn` key missing from either map, and for a `docsUrl` that isn't absolute `https?`.
- `tool/build_static_pages.dart [<directory>] [<docs-url>]`: defaults `build/web` and `https://docs.artur-rios.tech/moneta-docs`; refuses (exit 2) when `<directory>/index.html` is missing; empties and writes `<directory>/static-pages/`, copies `home.js` and `home.css` there.

- [ ] **Step 1: Failing tests:** `given both languages, when built, then each page has its lang attribute, the sign-in link /sign-in and its documentation links` (English: `<docs>/`, `<docs>/docs/sellers/` …; Portuguese: `<docs>/pt-br/`, `<docs>/pt-br/docs/sellers/` …); `given a key missing in Portuguese, when built, then it is refused naming the key`; `given text with <, & and quotes, when built, then it is escaped`; `given the pages, when built, then they load only /static-pages/home.css and /static-pages/home.js and nothing from another site`; `given the page, when built, then the switch links to /?lang=en and /?lang=pt-br`; `given the storage names, when compared with the app, then they match SecureSessionStore's key and languageKey`.
- [ ] **Step 2:** `flutter test test/tool` → FAIL.
- [ ] **Step 3:** Implement the HTML (spec's six sections, `<html lang="en">` / `lang="pt-BR"`, the app icon `icons/Icon-192.png`, colours from the theme seed `#1B6B4F`, responsive CSS), `home.css`, and `home.js`:
  - signed-in check: `localStorage.getItem(sessionStorageEntry) !== null` → `location.replace('/home')`;
  - language: when no `lang` query parameter and `localStorage[languageStorageEntry]` (JSON-encoded string, shared_preferences' web encoding) names the other language than `document.documentElement.lang`, `location.replace('/?lang=' + (pt ? 'pt-br' : 'en'))`;
  - the switch's links, on click, write the chosen language there (`'"pt"'` or `'"en"'`) before following;
  - every storage access in `try`/`catch`; the page stays on any error.
- [ ] **Step 4:** `flutter test test/tool` → PASS; `dart run tool/build_static_pages.dart build/web` after `flutter build web --release --no-web-resources-cdn` writes four files.
- [ ] **Step 5:** Confirm shared_preferences' web encoding of `moneta.language` in the browser: build, serve `build/web` with the Task 6 image, choose Português in the app, and read `localStorage` (or read `shared_preferences_web`'s async `setString` in the pub cache) — adjust `home.js` and its test if it differs. Record the finding in the commit body.
- [ ] **Step 6:** Commit `feat: generate the public home page`.

### Task 6: Serving it

**Files:**
- Modify: `docker/nginx.conf`, `Dockerfile`, `ci/build-web.sh`
- Test: `test/docker/nginx_conf_test.dart` (new)

**Interfaces:**
- nginx: `map "$arg_lang|$http_accept_language" $moneta_home_document` → `/static-pages/home.pt-br.html` when `lang` is `pt-br`, or when `lang` is empty and the first `Accept-Language` entry whose language is `pt` or `en` is `pt`; `/static-pages/home.en.html` otherwise (the regexes are the builder's; the test cases below pin the behaviour); `location = /` → `try_files $moneta_home_document =404` with the full header set; `location = /index.html` → `return 302 /;`.
- Dockerfile: `ARG MONETA_DOCS_URL=https://docs.artur-rios.tech/moneta-docs`; after `flutter build web`, `dart run tool/build_static_pages.dart build/web "$MONETA_DOCS_URL"`.
- `ci/build-web.sh`: the same generator run after its build.

- [ ] **Step 1: Failing tests** (pattern of heimdall-ui's `test/docker/nginx_conf_test.dart`): `given the configuration, when read, then / and /index.html have their locations`; `given every page location, when read, then it sends the fallback's headers`; `given the language map, when matched against en-US,en / pt-BR,pt / es,pt-BR / de / en,pt and ?lang=pt-br|en|xx, then it picks the expected page` (evaluate the map's regexes in Dart in order, as nginx does, first match wins).
- [ ] **Step 2:** `flutter test test/docker` → FAIL.
- [ ] **Step 3:** Implement nginx, Dockerfile and `ci/build-web.sh`.
- [ ] **Step 4:** `flutter test` → PASS. Then the image, on this machine's rootless engine: `docker build -t moneta-ui:home-check --build-arg MONETA_API_URL=https://moneta-api.example.test .`, run it on port 18080, and check with curl: `/` with `Accept-Language: pt-BR` → Portuguese page; `de` → English; `/?lang=pt-br` → Portuguese; `/index.html` → 302 `/`; `/sign-in` and `/checkout/x` → the app shell; `/static-pages/home.js` 200; the four page responses carry the same Content-Security-Policy, X-Frame-Options, nosniff and Referrer-Policy headers. Stop and remove the container and image afterwards.
- [ ] **Step 5:** Commit `feat: serve the public home page at /`.

### Task 7: Finish

**Files:**
- Modify: `CHANGELOG.md` (`[Unreleased]` → Added: the public home page; Changed: the signed-in home at `/home`, Sign out; Fixed: an expired session forgotten at startup), `README.md` if it lists the app's addresses.

- [ ] **Step 1:** CHANGELOG entry; `ci/analyze-and-test.sh` → PASS; `ci-check build-web .` → PASS.
- [ ] **Step 2:** Commit `docs: note the public home page`; push; open the pull request into `develop`, the body with the spec link, what was tested and the release steps.
- [ ] **Step 3:** Once its checks are green and the owner approved merging: merge; then the release as `moneta-ui`'s CONTRIBUTING.md says (`release/<version>` into `main`); Jenkins deploys to homologation and waits for the owner's Deploy.
