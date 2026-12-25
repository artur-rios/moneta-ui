import 'dart:convert';
import 'dart:io';

import 'package:bifrost_ui/static.dart';

/// The folder of the web build the public home page is written to; nginx serves one of its two pages at `/`
/// (IR-28).
const String staticPagesFolder = 'static-pages';

/// The page's script, under `tool/`; the build copies it to `/static-pages/home.js`.
const String homeScriptSource = 'static_pages/home.js';

/// The page's style sheet, under `tool/`; the build copies it to `/static-pages/home.css`.
const String homeStyleSource = 'static_pages/home.css';

/// The design system's style sheet, which the build writes beside `home.css` as `/static-pages/bifrost.css`
/// ([buildBifrostStyle]); the page links it before `home.css`, whose rules read its variables.
const String bifrostStyleFile = 'bifrost.css';

/// Where the Flutter build serves the Geist faces `bifrost_ui` bundles (its `fonts/`), under the web root: the app's
/// own copies, so the page loads its typeface from this origin (`font-src 'self'`) and nothing is copied twice.
const String geistFontFolder = 'assets/packages/bifrost_ui/fonts';

/// The Geist faces the page uses, by weight, as the files of [geistFontFolder] are named: body text, its strong
/// weight, buttons and titles, and the headings.
const Map<int, String> geistFaces = {
  400: 'Geist-Regular.ttf',
  600: 'Geist-SemiBold.ttf',
  700: 'Geist-Bold.ttf',
  800: 'Geist-ExtraBold.ttf',
};

/// The design system's style sheet for the page: Bifrost's variables (`bifrostCss`, which follow the system's light
/// or dark scheme), Moneta's accent, and an `@font-face` for each of [geistFaces] from [geistFontFolder]. A face that
/// hasn't arrived yet leaves the text in the system's fonts behind Geist in `--bf-font-sans` (`font-display: swap`),
/// so the page reads at once.
String buildBifrostStyle() => [
  bifrostCss,
  bifrostAccentCss['moneta']!,
  for (final MapEntry(key: weight, value: file) in geistFaces.entries)
    '@font-face{font-family:"Geist";font-style:normal;font-weight:$weight;'
        'font-display:swap;src:url("/$geistFontFolder/$file") format("truetype")}',
].join('\n');

/// The files of [geistFaces] missing from the web build in [directory], as paths under it; the build stops on any,
/// as a Flutter release that moved them would leave the page in the system's fonts.
List<String> missingFontFiles(String directory) => [
  for (final file in geistFaces.values)
    if (!File('$directory/$geistFontFolder/$file').existsSync())
      '$geistFontFolder/$file',
];

/// The browser-storage entry that holds the app's session on the web: flutter_secure_storage's default public key
/// and `SecureSessionStore`'s key. `home.js` reads whether it exists; a test keeps the two in step.
const String sessionStorageEntry = 'FlutterSecureStorage.moneta.session';

/// The browser-storage entry that holds the language picked in the app (`languageKey`, through
/// shared_preferences' web store, unprefixed, as a JSON string). `home.js` reads and writes it.
const String languageStorageEntry = 'moneta.language';

/// Every translation the page uses: the app's own title, tagline, intro sentence and Sign in, and its `publicHome`
/// words. A key missing from either language stops the build.
const List<String> homePageKeys = [
  'appTitle',
  'tagline',
  'homeIntro',
  'signIn',
  'publicHomeSkipLink',
  'publicHomeDocumentation',
  'publicHomeReadDocs',
  'publicHomeLanguage',
  'publicHomeAudienceTitle',
  'publicHomeSellersTitle',
  'publicHomeSellersBody',
  'publicHomeCustomersTitle',
  'publicHomeCustomersBody',
  'publicHomeDevelopersTitle',
  'publicHomeDevelopersBody',
  'publicHomeHowTitle',
  'publicHomeStep1Title',
  'publicHomeStep1Body',
  'publicHomeStep2Title',
  'publicHomeStep2Body',
  'publicHomeStep3Title',
  'publicHomeStep3Body',
  'publicHomeAccessTitle',
  'publicHomeAccessBody',
  'publicHomeFooter',
];

/// One language of the page: its file, `lang` attribute, `?lang=` value, its documentation's root under the site's,
/// the ARB file its words come from (for error messages) and the name of the language in itself.
typedef _Language = ({
  String file,
  String lang,
  String query,
  String docsRoot,
  String arb,
  String name,
});

const _Language _english = (
  file: 'home.en.html',
  lang: 'en',
  query: 'en',
  docsRoot: '',
  arb: 'app_en.arb',
  name: 'English',
);

const _Language _portuguese = (
  file: 'home.pt-br.html',
  lang: 'pt-BR',
  query: 'pt-br',
  docsRoot: '/pt-br',
  arb: 'app_pt.arb',
  name: 'Português',
);

/// The public home page in both languages, as `{file name: HTML}`: `home.en.html` and `home.pt-br.html`.
///
/// [english] and [portuguese] are the app's ARB files, decoded; [docsUrl] is the documentation site's root (an
/// absolute http or https address), under which `/pt-br/` is the Portuguese site and `/docs/sellers/`,
/// `/docs/customers/` and `/docs/developers/` the audiences' sections.
///
/// Throws an [ArgumentError] naming every key of [homePageKeys] missing from either file, or for a [docsUrl] that
/// isn't an absolute http or https address.
Map<String, String> buildHomePages({
  required Map<String, Object?> english,
  required Map<String, Object?> portuguese,
  required String docsUrl,
}) {
  final docs = Uri.tryParse(docsUrl);
  if (docs == null ||
      !docs.hasAuthority ||
      (docs.scheme != 'https' && docs.scheme != 'http')) {
    throw ArgumentError.value(
      docsUrl,
      'docsUrl',
      'the documentation address must be an absolute http or https address',
    );
  }
  final root = docsUrl.endsWith('/')
      ? docsUrl.substring(0, docsUrl.length - 1)
      : docsUrl;

  final missing = [
    for (final (language, words) in [
      (_english, english),
      (_portuguese, portuguese),
    ])
      for (final key in homePageKeys)
        if (words[key] is! String) '${language.arb}: $key',
  ];
  if (missing.isNotEmpty) {
    throw ArgumentError(
      'the public home page needs these translations: ${missing.join(', ')}',
    );
  }

  return {
    _english.file: _page(_english, english, root),
    _portuguese.file: _page(_portuguese, portuguese, root),
  };
}

/// Text and attribute values: `<`, `>`, `&`, quotes and apostrophes, but not `/`, so addresses stay readable.
const _escape = HtmlEscape(
  HtmlEscapeMode(escapeLtGt: true, escapeQuot: true, escapeApos: true),
);

String _page(_Language language, Map<String, Object?> words, String docsRoot) {
  String t(String key) => _escape.convert(words[key]! as String);
  final docs = _escape.convert('$docsRoot${language.docsRoot}');

  String switcher() {
    String link(_Language target) {
      final current = identical(target, language) ? ' aria-current="page"' : '';
      return '<a href="/?lang=${target.query}" lang="${target.lang}" '
          'hreflang="${target.lang}" data-language="${target.lang.substring(0, 2)}"$current>${target.name}</a>';
    }

    return '<span class="languages" role="group" aria-label="${t('publicHomeLanguage')}">'
        '${link(_portuguese)} <span aria-hidden="true">|</span> ${link(_english)}</span>';
  }

  String card(String audience, String title, String body) =>
      '''
        <li class="card">
          <h3>${t(title)}</h3>
          <p>${t(body)}</p>
          <a href="$docs/docs/$audience/">${t('publicHomeDocumentation')}</a>
        </li>''';

  String step(String title, String body) =>
      '''
        <li class="step">
          <h3>${t(title)}</h3>
          <p>${t(body)}</p>
        </li>''';

  return '''
<!DOCTYPE html>
<html lang="${language.lang}">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${t('appTitle')} — ${t('tagline')}</title>
  <meta name="description" content="${t('homeIntro')}">
  <link rel="icon" type="image/png" href="/favicon.png">
  <link rel="stylesheet" href="/static-pages/$bifrostStyleFile">
  <link rel="stylesheet" href="/static-pages/home.css">
  <script src="/static-pages/home.js"></script>
</head>
<body>
  <a class="skip" href="#content">${t('publicHomeSkipLink')}</a>
  <header class="top">
    <div class="wrap">
      <a class="brand" href="/?lang=${language.query}">
        <img src="/favicon.svg" alt="" width="32" height="32">
        <span>${t('appTitle')}</span>
      </a>
      <nav>
        <a href="$docs/">${t('publicHomeDocumentation')}</a>
        <a href="/sign-in">${t('signIn')}</a>
        ${switcher()}
      </nav>
    </div>
  </header>
  <main id="content">
    <section class="hero">
      <div class="wrap">
        <h1>${t('appTitle')}</h1>
        <p class="tagline">${t('tagline')}</p>
        <p class="intro">${t('homeIntro')}</p>
        <div class="actions">
          <a class="button primary" href="/sign-in">${t('signIn')}</a>
          <a class="button secondary" href="$docs/">${t('publicHomeReadDocs')}</a>
        </div>
        <div class="hero-art"><img src="/favicon.svg" alt="" width="144" height="144"></div>
      </div>
    </section>
    <section class="audiences" aria-labelledby="audiences">
      <div class="wrap">
        <h2 id="audiences">${t('publicHomeAudienceTitle')}</h2>
        <ul class="cards">
${card('sellers', 'publicHomeSellersTitle', 'publicHomeSellersBody')}
${card('customers', 'publicHomeCustomersTitle', 'publicHomeCustomersBody')}
${card('developers', 'publicHomeDevelopersTitle', 'publicHomeDevelopersBody')}
        </ul>
      </div>
    </section>
    <section class="how" aria-labelledby="how">
      <div class="wrap">
        <h2 id="how">${t('publicHomeHowTitle')}</h2>
        <ol class="steps">
${step('publicHomeStep1Title', 'publicHomeStep1Body')}
${step('publicHomeStep2Title', 'publicHomeStep2Body')}
${step('publicHomeStep3Title', 'publicHomeStep3Body')}
        </ol>
      </div>
    </section>
    <section class="access" aria-labelledby="access">
      <div class="wrap">
        <div class="note">
          <h2 id="access">${t('publicHomeAccessTitle')}</h2>
          <p>${t('publicHomeAccessBody')}</p>
        </div>
      </div>
    </section>
  </main>
  <footer>
    <div class="wrap">
      <span class="copyright">${t('publicHomeFooter')}</span>
      <a href="$docs/">${t('publicHomeDocumentation')}</a>
      ${switcher()}
    </div>
  </footer>
</body>
</html>
''';
}
