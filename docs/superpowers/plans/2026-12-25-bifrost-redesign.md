# moneta-ui on Bifrost Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild moneta-ui's look, logo and icons on Bifrost 0.1.0, the checkout first, without changing a flow, a text or a Key, and end with a pull request that shows before and after.

**Architecture:** moneta-ui takes `bifrost_ui` as a git dependency pinned to the tag `0.1.0`. `MonetaTheme` returns Bifrost's themes with Moneta's accent. The one page frame, `ResponsivePage`, becomes two looks on Bifrost's tokens: a *workspace* page (a floating panel on the ground with the page title in Bifrost's toolbar) and a *focused* page (one centred column, for paying and signing in). A theme-mode preference joins the language preference. Stripe's Payment Element is styled through its `appearance` option from the same tokens. Icons are copied from Bifrost's rendered set; the static public home takes Bifrost's CSS. A screenshot harness outside `test/` captures the main screens before and after.

**Tech Stack:** Flutter 3.50.1 (web only), `material_ui`, Riverpod, go_router, `bifrost_ui` 0.1.0, Stripe.js through `dart:js_interop`.

**Spec:** `docs/superpowers/specs/2026-12-24-bifrost-design.md` in the bifrost repository (`/home/dev/repositories/bifrost`): "Theme switch", "Logo family", "Seeing the screens", "Rollout after the pilot". The approved mock of Moneta's checkout is the `moneta()` screen of `docs/mockups/accents-and-logos.html` there. How an app adopts the package: bifrost `docs/adopting.md`, `docs/layout.md`, `docs/components.md`. The pilot this follows: heimdall-ui's branch `feature/bifrost-redesign` (its `tool/screenshots/`, `lib/shared/layout/page_layout.dart`, `test/support/icon_fingerprints.dart` are the models to copy from).

Work happens in `/home/dev/repositories/moneta-ui` on branch `feature/bifrost-redesign` from `develop`.

## Global Constraints

- Look only: no API, data, route or flow change. No new navigation, screens or settings beyond the theme switch (the spec's non-goal). Moneta has no navigation shell and gets none.
- No user-facing text changes, in English or Portuguese, except the theme switch's four new strings (Task 3). Every existing ARB key keeps its value.
- Every widget Key and every text the tests find stays, on the same kind of widget where a test reads the widget (`TextField` under `checkout-email`, exactly one `Text` inside `checkout-pay`, `TextButton` to cancel and `FilledButton` to confirm in dialogs, a `Scaffold` with snack bars through `ScaffoldMessenger`). An existing test is changed only when it asserts the old look; each such change is listed in the pull request.
- No colour literal and no token value typed in moneta-ui: colours from `Theme.of(context)` / `BifrostColors.of(context)`, sizes from `BifrostSpace`, `BifrostRadius`, `BifrostSizes`. A look problem every app would have is reported for Bifrost, not patched here.
- Moneta's own breakpoints stay (`lib/app/layout.dart`: under 600 compact, under 840 medium, from 840 expanded) and reach Bifrost's widgets through `BifrostWindowClassScope`.
- The page's Content-Security-Policy is not loosened: `docker/nginx.conf` is not edited. Fonts come from the Flutter build's own assets (`font-src 'self'`).
- The card fields stay Stripe's Payment Element behind `CardFields`; the token flow, `clientData` and what the page sends the API do not change.
- `yggdrasil.yml` is not touched. No release, no merge: the pull request is the owner's to merge.
- Tests first, named `given …, when …, then …` as CONTRIBUTING.md says. The gate is `ci/analyze-and-test.sh`; never two heavy runs at once. Commits: lowercase Conventional Commits, subject at most 50 characters, body wrapped at 72 saying why, authored as the owner, no trailer.
- The dependency's URL is Bifrost's public GitHub mirror, which does not exist yet: every command that resolves packages runs with `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=url.https://git.techcraftsmen.net/artur-rios/bifrost.insteadOf GIT_CONFIG_VALUE_0=https://github.com/artur-rios/bifrost` in its environment (never in a git config file) and `FLUTTER_SDK_DIR=~/sdk/flutter` for `ci/*.sh`. A `ci-check` cannot resolve the package until the mirror exists: do not run one, and say so.

## Review Focus

1. A customer on a 360 px phone paying in Portuguese: the details form, the 320 px card fields and the pay button are all reachable by scrolling, nothing overflows, and the longest button label ("Save card and start the trial" in pt) wraps or fits. Test in Task 4.
2. The theme changes (system or switch) while the card fields are mounted with a card half typed: the fields are not remounted and take the new appearance. Test in Task 4.
3. Dark mode on a payment page: the Payment Element is told to be dark with the same surface and text tones as the fields around it, not a white block. Test in Task 4 on the options; seen in a real browser in Task 4.
4. A returning visitor: the chosen theme mode is restored at startup, and someone who never chose follows the system. Test in Task 2.
5. A 360 px window on every main screen of the seller area, in both languages: no overflow error, every action reachable. Test in Task 5.

---

### Task 1: Screenshot harness and the "before" set

**Files:**
- Create: `tool/screenshots/capture_test.dart`, `tool/screenshots/screenshot_support.dart`
- Modify: `test/support/pump_app.dart` (one optional `Size size` parameter, default the present 1280 by 1600)

**Interfaces:**
- Produces: `Future<void> capture(WidgetTester tester, String name)` writing `build/screenshots/<set>/<name>_<theme>_<width>.png`, `<set>` from `--dart-define=SHOTS=<set>` (default `after`); `Future<void> loadScreenshotFonts()`.

The harness is a test file outside `test/`, so `ci/analyze-and-test.sh` never runs it (`flutter test` takes `test/`); `dart format` and `flutter analyze` do cover `tool/`. It renders real pixels with real fonts (heimdall-ui's `tool/screenshots/screenshot_support.dart` shows how: fonts from `FontManifest.json` plus Roboto from the SDK's cache, a `RepaintBoundary`, `toImage` inside `runAsync`, real shadows) and asserts nothing about the look.

- [ ] **Step 1: Write the support file and the capture test.** For each theme in `{light, dark}` (the platform brightness: the app follows the system today) and each size in `{360×760, 768×1024, 1440×900}`, pump these through the real app with `pumpApp` and the fixtures the existing screen tests use:

  | Name | Screen and state |
  |---|---|
  | `checkout-details` | `/checkout/<id>`: summary, the details form empty, coupon field |
  | `checkout-pay` | the same after the details are saved and "Pay by card" loaded the (fake) card fields, a trial product |
  | `checkout-notice` | a refused payment: the notice shown |
  | `checkout-paid` | the paid state |
  | `bill` | `/bills/<id>` with an overdue bill |
  | `customer-area` | `/customer-area` signed in: subscriptions, saved cards, bills |
  | `sign-in` | `/sign-in` |
  | `home` | `/home` for a platform admin with two sellers |
  | `seller-home` | `/sellers/<id>` |
  | `customers` | the customers list with rows |
  | `customer` | one customer: subscriptions and bills |
  | `catalogue` | products with prices |
  | `integrations` | one integration with keys and an endpoint |
  | `team` | the team list |
  | `team-dialog` | the same with a confirmation open |
  | `reports` | a month of totals |

  The fake card fields draw a 320 px placeholder labelled as Stripe's fields, so the page's height is the real one.
- [ ] **Step 2: Run** `flutter test tool/screenshots/capture_test.dart --dart-define=SHOTS=before`. Expected: 96 PNGs in `build/screenshots/before/`, text readable, icons drawn. Look at eight of them.
- [ ] **Step 3: Keep the set:** copy to `/home/dev/repositories/.superpowers/pilot/moneta/before/`.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`. Expected: PASS, the test count unchanged.
- [ ] **Step 5: Commit** `test: add a screenshot harness for the main screens`.

### Task 2: Depend on Bifrost, swap the theme, keep a theme mode

**Files:**
- Modify: `pubspec.yaml`, `pubspec.lock`, `lib/app/theme.dart`, `lib/app/app.dart`, `lib/shared/preferences.dart`, `lib/features/integrations/presentation/integrations_screen.dart` (the `monospace` style), `tool/screenshots/screenshot_support.dart`
- Create: `lib/shared/theme_mode.dart`
- Test: `test/app/theme_test.dart`, `test/shared/theme_mode_test.dart`

**Interfaces:**
- Consumes: `BifrostTheme.light/dark({required BifrostAccent accent})`, `BifrostAccents.moneta`, `BifrostColors`, `BifrostTextStyles.mono`, `loadBifrostFonts()` from `package:bifrost_ui/testing.dart`.
- Produces: `MonetaTheme.light()` and `.dark()` keep their names. `const themeModeKey = 'moneta.theme'` (in `SharedPreferencesStore.keys`); `final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>` with `Future<void> choose(ThemeMode mode)`, stored as `system`, `light` or `dark`, anything else reads as system.

- [ ] **Step 1: Add the dependency** (`ref: 0.1.0`, `path: packages/bifrost_ui`, the GitHub URL as in bifrost's `docs/adopting.md`) and run `flutter pub get` with the environment rewrite.
- [ ] **Step 2: Write the failing tests:** light and dark themes carry `BifrostColors` and their primary is `BifrostAccents.moneta.light` / `.dark`; with no stored value the provider is `ThemeMode.system`; with `dark` stored it starts dark; `choose(ThemeMode.light)` writes `light`; a stored unknown value reads as system; `MonetaApp`'s `MaterialApp` takes its `themeMode` from the provider.
- [ ] **Step 3: Run them.** Expected: FAIL.
- [ ] **Step 4: Implement.** `theme.dart` becomes the two one-line functions; `app.dart` passes `themeMode: ref.watch(themeModeProvider)`; the `monospace` style becomes `BifrostTextStyles.mono`; the harness loads Bifrost's fonts.
- [ ] **Step 5: Run** `ci/analyze-and-test.sh`. For each failing test decide: it asserts the old look (update, note for the pull request) or it found a regression (fix the cause here, or report it for Bifrost). Expected after that: PASS.
- [ ] **Step 6: Commit** `feat: take the theme from bifrost`.

### Task 3: The page frame, titles and the theme switch

**Files:**
- Modify: `lib/app/responsive_page.dart`, `lib/app/layout.dart` (a mapping to `BifrostWindowClass`), every screen that calls `ResponsivePage` (33 call sites in 29 files), `lib/features/sellers/presentation/platform_header.dart`, `l10n/app_en.arb`, `l10n/app_pt.arb`, the generated `lib/app/l10n/*`
- Create: `lib/shared/theme_mode_button.dart`, `lib/shared/layout/page_layout.dart`, `assets/brand/mark.png` with `2.0x/` and `3.0x/` (from bifrost `logos/moneta/dist/flutter/`), registered in `pubspec.yaml`
- In the bifrost repository, on a branch `feature/moneta` from its `develop`: `logos/logos.json` (Moneta's `render: true`), the generated `logos/moneta/dist/`
- Test: `test/app/responsive_page_test.dart`, `test/shared/theme_mode_button_test.dart`

**Interfaces:**
- Consumes: `BifrostScaffold` (with `destinations: const []` it draws no navigation: one floating panel on the ground from medium up, edge to edge in compact, and its display toolbar), `BifrostPanel`, `bifrostPageInset`, `BifrostSizes.formMax` / `readingMax` / `listMax`, `BifrostWindowClassScope`.
- Produces:
  - `ResponsivePage({required List<Widget> children, String? title, List<Widget> actions = const [], PageKind kind = PageKind.workspace, PageWidth width = PageWidth.reading, Key? key})`.
  - `enum PageKind { workspace, focused }`, `enum PageWidth { form, reading, list }`.
  - `ThemeModeButton` (a `ConsumerWidget`): one icon button with the tooltip `themeModeTooltip` that opens a menu of the three modes, the current one checked; Keys `theme-mode`, `theme-mode-system`, `theme-mode-light`, `theme-mode-dark`.
  - ARB keys `themeModeTooltip` ("Theme" / "Tema"), `themeModeSystem` ("System" / "Sistema"), `themeModeLight` ("Light" / "Claro"), `themeModeDark` ("Dark" / "Escuro").

The two looks:
- **Workspace** (the seller area, the platform pages, `/home`, the customer area): `BifrostScaffold` without destinations, window class from `WindowSize`; `appBar: AppBar(title: Text(title), actions: [...actions, ThemeModeButton()])`; the body scrolls, padded by the page inset, its column start-aligned and capped by `width`. The screen's first child, today `Text(title, style: headlineMedium)` (or `displaySmall` on `/home`), moves to `title:`; controls that sat in that title's row (Sign out, the seller switcher, `LanguageSwitch`) move to `actions:` with their Keys. `PlatformHeader`'s buttons stay a row at the top of the body.
- **Focused** (checkout, bill, add card, sign-in, forgot and reset password, invitation, customer sign-in and link, not found): no toolbar. On the ground from medium up, one centred column `BifrostSizes.formMax` wide (the checkout and the bill take `readingMax` from expanded, for Task 4's two columns); a top row with the mark (32), the app's name (`appTitle`) in the title style, then `actions` and `ThemeModeButton` at the end; under it the content on a floating panel; the title as the panel's first line in the headline style. In compact the panel is edge to edge on the background. A compact window too narrow for the top row's controls puts `LanguageSwitch` on its own row under it, end-aligned.

Both keep one `Scaffold` in the tree and scroll as one page.

- [ ] **Step 1: Render Moneta's set in bifrost** (branch `feature/moneta` from `develop`; the generator as `ci/tools.sh` runs it; `ci/tools.sh` must pass with the new files), look at `logos/moneta/dist/contact-sheet.png`, and commit there (`feat: render moneta's icon set`). Do not push: the controller does.
- [ ] **Step 2: Write the failing tests:** at 1280 a workspace page shows its title in the app bar and a `ThemeModeButton`; its content's left edge equals the title's; at 360 there is no panel margin; a focused page at 1280 is at most `formMax` wide and centred, shows the mark and "Moneta", and has no `AppBar`; choosing "Dark" in the button's menu sets the provider and the app's theme; the menu's current mode is the checked one; the four new strings exist in both languages; at 360 with the language switch a focused page throws no overflow.
- [ ] **Step 3: Run.** Expected: FAIL.
- [ ] **Step 4: Implement** the frame, then move each screen's title and title-row controls (a mechanical edit per screen: same string, same Keys; choose `kind` and `width` per screen: lists and tables `list`, records and settings `reading`, single forms `form`).
- [ ] **Step 5: Run** `ci/analyze-and-test.sh` and regenerate the l10n files (`flutter gen-l10n`; CI fails on drift). Expected: PASS; changed assertions noted.
- [ ] **Step 6: Capture** `SHOTS=after` and look at `home`, `seller-home`, `customers`, `sign-in` and `checkout-details` at the three sizes in both themes: titles on the inset keyline, panels floating from 768 up, nothing clipped.
- [ ] **Step 7: Commit** `feat: give the pages the bifrost frame`.

### Task 4: The checkout, the bill page and the card fields

**Files:**
- Modify: `lib/features/checkout/presentation/checkout_screen.dart`, `card_fields.dart`, `lib/features/checkout/data/stripe_bridge.dart`, `stripe_bridge_web.dart`, `stripe_bridge_stub.dart`, `lib/features/bills/presentation/bill_screen.dart`, `lib/features/customer_area/presentation/add_card_screen.dart`
- Create: `lib/features/checkout/presentation/stripe_appearance.dart`, `lib/shared/widgets/notice.dart`
- Test: `test/features/checkout/stripe_appearance_test.dart`, `test/features/checkout/checkout_layout_test.dart`, `test/shared/widgets/notice_test.dart`

**Interfaces:**
- Produces:
  - `Map<String, Object?> stripeAppearance(ThemeData theme)`: pure Dart, Stripe's Appearance object: `theme` `'night'` when the theme is dark, else `'stripe'`; `variables` `colorPrimary`, `colorBackground`, `colorText`, `colorTextSecondary`, `colorDanger` as `#rrggbb` from the theme's tokens, `borderRadius` and `spacingUnit` in px from the tokens, `fontFamily` the system stack, `fontSizeBase` the body size; `rules` for `.Input` (1 px border in the field-border tone, no shadow) and `.Input:focus` (accent border), `.Label` (muted).
  - `StripeBridge.mount(Object host, CardEntry entry, String locale, Map<String, Object?> appearance)` and `void updateAppearance(Map<String, Object?> appearance)` (Stripe's `elements.update({appearance})`).
  - `CardFields.view(CardEntry entry, String languageCode)` keeps its signature: `StripeCardFields.view` reads the theme in a `Builder`, passes the appearance at mount and calls `updateAppearance` when the theme changes, without remounting.
  - `Notice({required String message, BifrostTone tone = BifrostTone.error, Key? key})`: the one banner (an icon and the text on the tone's tint, radius from the tokens) replacing the two private `_Notice` classes, with their Keys (`checkout-notice`, the bill's).

Layout, after the mock: from expanded the checkout is two columns in the panel, the steps on the left and the summary card on the right, top-aligned; below that, one column with the summary first, as today. The summary's trial line is a `BifrostStatusPill`; its price lines keep their Keys and texts. Fields are full width in their column; the primary button of each step is full width; "Leave without paying" stays a text button under them. The states (missing, expired, canceled, suspended, processing, paid) keep their texts and Keys; the paid and processing states get the success and neutral tone's icon, the missing and failed ones the error tone's. The bill page and the add-card page take the same frame, notice and button rules.

- [ ] **Step 1: Write the failing tests:** `stripeAppearance` in dark gives `night` and the dark tokens' hex values, in light `stripe` and the light ones, and every colour is a 7-character hex; with a fake bridge, mounting passes the appearance of the current theme, and switching the theme mode calls `updateAppearance` once with the other theme's and does not mount again (Review Focus 2); at 360 in Portuguese with the card fields shown, nothing overflows and `checkout-pay` can be scrolled into view and tapped (Review Focus 1); at 1440 the summary is to the right of the details form, at 768 above it; the notice has an icon and its text contrast passes `textContrastGuideline` in both themes.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** `stripe_bridge_web.dart` adds `appearance` to the object it gives `stripe.elements(...)` beside the `clientData` options and keeps the `elements` object for `update`.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`. Expected: PASS; the existing checkout, bill and add-card tests unedited except their fake bridges' new parameter, if any implements `StripeBridge`.
- [ ] **Step 5: See the real Payment Element.** Stripe's frame cannot be drawn by `flutter test`. Write the two appearance maps to JSON from a test (`build/stripe-appearance-{light,dark}.json`), and with a scratch HTML page outside the repository mount a Payment Element in deferred mode (`mode: 'payment'`, an amount and `brl`) with each map, using the sample publishable test key from Stripe's public documentation, in Chromium from the Playwright image already on this machine (network on, pull nothing), on a page whose background and text are the theme's. Screenshot at 360 and 1280, light and dark; the console must show no Stripe warning about the appearance. Keep the four images in `/home/dev/repositories/.superpowers/pilot/moneta/stripe/`. If Stripe cannot be reached, say exactly that and do not claim the look.
- [ ] **Step 6: Capture** `SHOTS=after`; look at the four checkout captures and `bill` at the three sizes in both themes beside their "before" and the mock.
- [ ] **Step 7: Commit** `feat: restyle the checkout and the card fields`.

### Task 5: Screen pass

**Files:**
- Modify: screens under `lib/features/**/presentation/`, `lib/app/home_screen.dart`, `lib/app/not_found_screen.dart`, `lib/shared/session/*_screen*.dart`, only where the captures show a problem
- Test: `test/app/compact_screens_test.dart`

- [ ] **Step 1: Write the failing test** (Review Focus 5): each screen of the harness's table, and the settings, payment accounts, coupons, disputes, history and deliveries screens, pumped at 360 by 760 in English and in Portuguese, throws no exception. Run it; fix what it finds first.
- [ ] **Step 2: Capture** `SHOTS=after` (add the six screens above to an `extra` set at 360 and 1440) and look at every image beside its "before". Per screen, both themes, three sizes: the title is the loudest thing; one keyline for title and content; cards are the card tone on the panel and fills on cards are visible; lists fit (a `ListTile` row may wrap its trailing actions under the text in compact); forms are at most `formMax` wide with a full-width primary button in compact; error texts and the suspended and warning cards use `Notice` or the tone's colour with an icon, never colour alone; state values (a subscription's, a dispute's, a delivery's, an invitation's) are `BifrostStatusPill`s with the same label; the `Wrap` of nine buttons on the seller's home stays nine buttons with their Keys (a navigation shell is not added); nothing overflows or clips; dark has no light-only surface.
- [ ] **Step 3: Fix** with layout-only edits. A problem that needs a text, Key, route or behaviour change goes on a "Not done" list for the pull request. A fault every app would have is described for Bifrost (screen, widget, tones or sizes) and left.
- [ ] **Step 4: Repeat** until a full look finds nothing. Run `ci/analyze-and-test.sh`. Expected: PASS.
- [ ] **Step 5: Commit** `feat: fit the screens to the new layout`.

### Task 6: Dialogs on a phone

**Files:**
- Modify: the 17 files with dialogs (`grep -rln "AlertDialog(\|SimpleDialog(" lib`)
- Test: `test/shared/dialogs_test.dart`

**Interfaces:**
- Consumes: `showBifrostDialog`, `showBifrostDialogRoute`, `BifrostDialogLayout`, `BifrostDialogSize` (bifrost `docs/components.md`, "Dialogs").

From medium up every dialog stays the dialog it is. In compact a confirmation (a question and two buttons) is a bottom sheet and a form dialog (product, price, coupon, name, endpoint, change plan, refund, cancel subscription, choose methods) is a full-screen form, with the same title, fields, buttons, Keys and result; each is still closed with `Navigator.pop`. `PayBillDialog` (a `SimpleDialog` of options) becomes a bottom sheet in compact with the same option Keys. The receipt dialog is a full-screen page in compact.

- [ ] **Step 1: Write the failing tests:** one confirmation (remove a team member), one form dialog (the product form) and the pay-bill options, each at 360: no `AlertDialog` in the tree, the same Keys and texts found, confirming returns the same result to the screen; each at 1280: still an `AlertDialog` / `SimpleDialog`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** file by file, running that feature's tests after each.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`; capture `team-dialog` and add `product-dialog` at 360 and 1440 to the harness; look at them. Expected: PASS.
- [ ] **Step 5: Commit** `feat: adapt the dialogs to a phone`.

### Task 7: Logo, icons and the web shell

**Files:**
- Replace, from bifrost `logos/moneta/dist/web/` (rendered in Task 3): `web/favicon.png`, `web/icons/Icon-{192,512}.png`, `web/icons/Icon-maskable-{192,512}.png`; add `web/favicon.svg`, `web/favicon-16.png`, `web/favicon-48.png`, `web/apple-touch-icon.png`
- Modify: `web/index.html`, `web/manifest.json`
- Create: `test/support/icon_fingerprints.dart`
- Test: `test/web/web_shell_test.dart`

- [ ] **Step 1: Write the failing tests:** every icon file exists and matches the pinned length and FNV-1a fingerprint (heimdall-ui's `icon_fingerprints.dart` with `--write`); `manifest.json`'s `background_color` and `theme_color` are the logo tile's colour, no longer Flutter's `#0175C2`, and its description equals `index.html`'s; `index.html` links `favicon.svg`, the 32 px PNG, `apple-touch-icon.png`, and names a `theme-color` for each colour scheme.
- [ ] **Step 2: Run.** Expected: FAIL (seen RED with the placeholders in place).
- [ ] **Step 3: Copy and wire.** The manifest's description takes `index.html`'s present wording only if both files are meant to say the same; if they differ on purpose (the manifest mentions Pix), leave both and drop that assertion, saying so.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`, then `ci/build-web.sh` locally. Expected: PASS; `build/web/favicon.svg` is the temple.
- [ ] **Step 5: Commit** `feat: replace the logo and the web icons`.

### Task 8: The static public home

**Files:**
- Modify: `tool/static_pages/home.css`, `tool/src/static_pages.dart`, `tool/build_static_pages.dart`
- Test: `test/tool/static_pages_test.dart`

**Interfaces:**
- Consumes: `bifrostCss` and `bifrostAccentCss['moneta']` from `package:bifrost_ui/static.dart`.

- [ ] **Step 1: Write the failing tests:** the built pages link a stylesheet that holds Bifrost's variables and Moneta's accent; `home.css` has no hex colour of the old palette (`#1b6b4f`, `#12503a`, `#e6f2ec`, `#17201c`, `#4a5a53`, `#d5e2db`, `#f5f9f7`) and follows `prefers-color-scheme`; the page still has no inline style or script; the set of files the page loads is the old set plus the new stylesheet and the font files, all same-origin; the brand image is the new mark.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** The build writes Bifrost's CSS beside `home.css`; `home.css` uses `var(--bf-*)` (brand → accent, ink → text, muted → muted, line → border, paper → background, wash → ground or raised), pills and radius 12 from the tokens, the type scale, and `@font-face` for the Geist faces it uses from the Flutter build's own copies (`/assets/packages/bifrost_ui/fonts/`, confirm in `build/web`), system stack as fallback. `home.js` is not touched.
- [ ] **Step 4: Run** the test file, then `ci/build-web.sh`, and open the two built pages in the Playwright container (offline) at 360 and 1280, light and dark; capture the same four from `develop`'s build first as "before". Look at all eight.
- [ ] **Step 5: Commit** `feat: put the public home on bifrost`.

### Task 9: Changelog, evidence and the pull request

**Files:**
- Modify: `CHANGELOG.md`

- [ ] **Step 1: CHANGELOG** under `[Unreleased]`, in the file's style: `### Changed` the new look (light and dark, phone to desktop), the checkout's two columns on a desktop and the card fields following the theme, dialogs as sheets on a phone, the public home; `### Added` the theme switch (System, Light, Dark, remembered), the logo and the web icons.
- [ ] **Step 2: Final run:** `ci/analyze-and-test.sh`, `ci/api-client-drift.sh`, `ci/build-web.sh`, one at a time. Capture the final sets and copy `after` to `/home/dev/repositories/.superpowers/pilot/moneta/after/`.
- [ ] **Step 3: Stop.** The controller builds the comparison sheets, pushes and opens the pull request after the whole-branch review.
