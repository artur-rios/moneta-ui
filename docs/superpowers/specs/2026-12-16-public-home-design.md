# Public home page — design

Date: 2026-12-16. Repositories: `moneta-ui` (the page), `moneta-docs` (the requirement that asks for it).

## Intent

`https://moneta.techcraftsmen.net/` is Moneta's front door, and today it shows three lines of text and nothing a
visitor can do: the Flutter app's home for a signed-out visitor is the title, the tagline and one sentence, with no way
to sign in (the sign-in page exists at `/sign-in`, but nothing links to it). The owner wants an institutional home
like Heimdall's (`https://heimdall.techcraftsmen.net/`): what Moneta is and for whom, how it works, and a Sign in
button.

## Goals

- `/` is a real home page: what Moneta is, for whom, how it works, and how to get in, in Portuguese (Brazil) and
  English.
- A visitor can sign in from it in one click.
- It shows at once: plain HTML, readable without JavaScript and by search engines.
- Someone already signed in who opens `/` lands in the app, as today.

## Non-goals

- Pricing, plans or a waiting list: Moneta charges sellers nothing in the first version (BR-03) and sellers are
  invited by the platform admin (no public sign-up). The page says so instead.
- Legal pages (terms, privacy): not part of this change.
- Changing the documentation site (`docs.artur-rios.tech/moneta-docs/`, IR-19); the home links to it.

## Anti-goals

- Words written twice. The page's text comes from the app's own translation files, so the app and the page can't
  drift, and a missing translation fails the build.
- A page that loads anything from another site: it must pass the current Content Security Policy unchanged (IR-17).

## Approaches (decided in the conversation)

- **A. Heimdall's way — chosen.** A static page generated at build time, served by nginx at `/`; the app's own home
  moves to `/home`. Instant, no JavaScript needed, readable by search engines; costs a small generator, nginx routes
  and their tests.
- **B. In the Flutter app.** The same sections as widgets at `/`. Smaller, but nothing shows until about 4 MB of app
  code loads, and search engines see an empty shell. Rejected for that.

## The requirement first (moneta-docs)

`moneta-docs`' CONTRIBUTING says a change to what Moneta does starts in its specifications. One pull request there,
merged before the code:

- **IR-28** in the Operations & Infrastructure Document: "`moneta-ui`'s web build shall serve, at `/`, a public home
  page generated at build time as static HTML, in Portuguese (Brazil) and English, from the app's own translations:
  what Moneta is and for whom, how a seller starts, that sellers join by invitation and pay nothing in the first
  version, and links to sign in and to the documentation. A browser signed in to the app is taken to the app's home,
  at `/home`." Its traceability row, and the README's roadmap note (M-01 covers IR-01 to IR-27; IR-28 is delivered
  outside the milestones, as a fix to the first release).

## The page

Sections, top to bottom (the visual style is the builder's: Moneta's colours from the app's theme, a system font
stack so no font is fetched, responsive from one column on a phone to a wide layout):

1. **Header:** "Moneta" (with the app's icon), links **Documentation** and **Sign in**, and a **Português | English**
   switch.
2. **Hero:** the title, the tagline ("Payments for small sellers"), the intro sentence the app already has, a primary
   **Sign in** button and a secondary **Read the documentation** link.
3. **Three audiences**, as the documentation site has them: for sellers, for customers, for developers, a sentence
   each, each linking to its section of the documentation.
4. **How it works**, three steps: you are invited; you connect your own Stripe account and build your catalogue; your
   app opens checkouts through the App API (or the `ArturRios.Billing.Moneta` package) and Moneta runs the
   subscriptions.
5. **Access note:** sellers join by invitation, and Moneta charges nothing in the first version; cards through Stripe
   now, Pix and invoices later.
6. **Footer:** © Artur Rios, the documentation link, and the language switch again.

The words: new keys in `l10n/app_en.arb` and `l10n/app_pt.arb` (and `app_pt_BR.arb` where the app keeps
Brazil-specific text), prefixed `publicHome`. The existing `appTitle`, `tagline` and `homeIntro` are reused.
**`homeIntro` is reworded to what the first release does (my call):** it says "Card and Pix payments, subscriptions
and invoices", but Pix and invoices come later; the hero would contradict the access note. Once `HomeScreen` no longer
shows it, only the page uses it. `web/index.html`'s meta description, which makes the same claim, changes with it. The
generator reads the ARB files directly (JSON), so the app and the page share one source; a key missing from either
language stops the build.

**Links:**
- Sign in: `/sign-in`, the app's existing page.
- Documentation: `MONETA_DOCS_URL`, a new optional build argument of the image (default
  `https://docs.artur-rios.tech/moneta-docs`), with `/pt-br/` added for the Portuguese page, and `/docs/sellers/`,
  `/docs/customers/`, `/docs/developers/` for the three audiences. A default means yggdrasil's stack needs no change.

## How it is served

- `tool/build_static_pages.dart` (run by the Dockerfile after `flutter build web`, and by `ci/build-web.sh` so the
  `build-web` check covers it) writes `build/web/static-pages/home.en.html`, `home.pt-br.html`, `home.css` and
  `home.js`. The logic lives in `tool/src/static_pages.dart` as pure functions, unit-tested.
- `docker/nginx.conf`:
  - `location = /` serves the Portuguese page when `?lang=pt-br`, the English one when `?lang=en`, and otherwise by
    the browser's `Accept-Language` with the app's own rule (`MonetaLocales.resolve`): the first entry that is `pt`
    or `en` decides (`es, pt-BR` → Portuguese), English when neither appears. The switch links to `/?lang=pt-br` and
    `/?lang=en`.
  - **The page and the app share the language choice (my call).** The app keeps a chosen language in
    shared_preferences under `moneta.language` (FR-EM-04). `home.js` reads that entry: when it names the other
    language than the page's and the address has no `?lang=`, it replaces the page with `/?lang=<it>`. The page's
    switch writes the same entry before following its link, so signing in afterwards opens the app in that
    language. The entry's storage name and value encoding are shared_preferences' web ones; a test keeps them in
    step with `languageKey`.
  - Every location that serves a page repeats the full set of headers (nginx doesn't inherit `add_header`), checked
    by a test as heimdall-ui's `test/docker/nginx_conf_test.dart` does.
  - `/index.html` addressed directly redirects to `/`, so the shell is never the home.
- **A signed-in browser at `/`:** `home.js`, loaded in the page's head without `defer`, checks whether the app's
  session entry exists in the browser's storage (`FlutterSecureStorage`'s entry for `moneta.session` in
  `localStorage`; only its presence is read, never its value) and, if so, replaces the page with `/home`. A test
  keeps the entry's name in step with `SecureSessionStore`. A storage error leaves the page as it is.
- **An expired session (my call).** The token lasts an hour, and today an expired entry stays in storage until an
  API call is refused, so `home.js` would send its visitor to the app forever. The app now deletes a stored session
  it finds expired when it reads it at startup. A visitor with an expired session therefore goes `/` → `/home`, the
  app forgets the session and loads `/` again, and from then on sees the public page. The session stays in
  `localStorage` (no change to how long members stay signed in).

## The app's side

- `HomeScreen` moves from `/` to `/home`, and becomes signed-in only. A signed-out visitor at `/home` (an expired
  session, a bookmark) gets the public page with a full page load, where Sign in is one click away. Its signed-out
  branch (the intro text) is removed.
- `redirectFor`'s default after sign-in and the team page after leaving a seller go to `/home` instead of `/`.
- **The not-found page's "Go to the home page" (my call):** signed in, `/home`; signed out (typically a customer with
  a broken checkout or bill link), the public page with a full load, not a sign-in form they can't use. The
  integration journey in `integration_test/app_test.dart` that expects "Payments for small sellers" after that tap
  changes with it.
- The app keeps a `/` route only for in-app navigation that still reaches it: signed in, it redirects to `/home`;
  signed out, it loads the public page with a full page load (go_router can't show it).
- **Sign out (builder's addition, the owner may strike it):** `/home` gets a **Sign out** button, since a signed-in
  visitor at `/` is now always taken to the app. It forgets the session (`SessionController.signOut`) and loads the
  public page.

## Constraints

- Flutter 3.50.1 and the repository's own conventions: tests named Given-When-Then, every user-facing string from
  `l10n/`, the checks `analyze-and-test`, `api-client-drift`, `integration`, `build-web` green.
- The Content Security Policy is unchanged: the page uses only its own CSS, script and images.
- No new dependency.

## Delivery

1. `moneta-docs`: `feature/public-home` with IR-28, merged into `develop` (no release needed: the site publishes
   from `main` with Moneta's next docs release).
2. `moneta-ui`: `feature/public-home`, test first, into `develop`, with a CHANGELOG entry under `[Unreleased]`.
3. A `moneta-ui` release (`release/<version>`, the version by its CONTRIBUTING's rules) into `main`; Jenkins deploys
   it to homologation, then waits for the owner's Deploy to production.

## Left to the builder

- The visual design within the constraints above, and the HTML structure.
- The exact wording in both languages, within the sections above (the owner reviews it in the pull request).
- How the generator's tests and the nginx test are split into files.
