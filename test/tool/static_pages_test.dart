import 'dart:convert';
import 'dart:io';

import 'package:bifrost_ui/static.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../tool/src/static_pages.dart';
import '../support/fake_api.dart';

const _docs = 'https://docs.example.test/moneta-docs';

/// Every word the page uses, each marked with its language so a test can tell which file it came from.
Map<String, Object?> _words(String language) => {
  for (final key in homePageKeys) key: '$language $key',
};

Map<String, Object?> _arb(String name) =>
    jsonDecode(File('l10n/$name').readAsStringSync()) as Map<String, Object?>;

Map<String, String> _build({
  Map<String, Object?>? english,
  Map<String, Object?>? portuguese,
  String docsUrl = _docs,
}) => buildHomePages(
  english: english ?? _words('en'),
  portuguese: portuguese ?? _words('pt'),
  docsUrl: docsUrl,
);

Iterable<String> _addresses(String html) =>
    RegExp(r'''(?:href|src)="([^"]*)"''')
        .allMatches(html)
        .map((match) => match.group(1)!);

/// Records the key the session store writes under.
class _RecordingStorage extends Fake implements FlutterSecureStorage {
  final keys = <String>[];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => keys.add(key);
}

void main() {
  test('given both languages, when built, then each page has its lang attribute, its sign-in link and its documentation links', () {
    final pages = _build();

    final english = pages['home.en.html']!;
    expect(english, contains('<html lang="en">'));
    expect(english, contains('en publicHomeSellersBody'));
    expect(_addresses(english), contains('/sign-in'));
    expect(
      _addresses(english),
      containsAll([
        '$_docs/',
        '$_docs/docs/sellers/',
        '$_docs/docs/customers/',
        '$_docs/docs/developers/',
      ]),
    );

    final portuguese = pages['home.pt-br.html']!;
    expect(portuguese, contains('<html lang="pt-BR">'));
    expect(portuguese, contains('pt publicHomeSellersBody'));
    expect(_addresses(portuguese), contains('/sign-in'));
    expect(
      _addresses(portuguese),
      containsAll([
        '$_docs/pt-br/',
        '$_docs/pt-br/docs/sellers/',
        '$_docs/pt-br/docs/customers/',
        '$_docs/pt-br/docs/developers/',
      ]),
    );
    expect(_addresses(portuguese), isNot(contains('$_docs/docs/sellers/')));
  });

  test('given a documentation address with a trailing slash, when built, then its links have no double slash', () {
    final english = _build(docsUrl: '$_docs/')['home.en.html']!;

    expect(_addresses(english), contains('$_docs/docs/sellers/'));
    expect(english, isNot(contains('moneta-docs//')));
  });

  test('given a key missing in Portuguese, when built, then it is refused naming the key', () {
    final portuguese = _words('pt')..remove('publicHomeStep2Body');

    expect(
      () => _build(portuguese: portuguese),
      throwsA(
        isA<ArgumentError>().having(
          (error) => '${error.message}',
          'message',
          allOf(contains('publicHomeStep2Body'), contains('app_pt.arb')),
        ),
      ),
    );
  });

  test('given a documentation address that is not http or https, when built, then it is refused', () {
    expect(() => _build(docsUrl: 'javascript:alert(1)'), throwsArgumentError);
    expect(() => _build(docsUrl: '/moneta-docs'), throwsArgumentError);
  });

  test('given text with <, & and quotes, when built, then it is escaped', () {
    final english = _words('en')
      ..['publicHomeSellersBody'] = 'Tom & <b>"Jerry\'s"</b>';

    final html = _build(english: english)['home.en.html']!;

    expect(
      html,
      contains('Tom &amp; &lt;b&gt;&quot;Jerry&#39;s&quot;&lt;/b&gt;'),
    );
    expect(html, isNot(contains('<b>')));
  });

  test('given the pages, when built, then they load only their own style sheets, script, icon and mark, and nothing from another site', () {
    for (final html in _build().values) {
      final loaded = RegExp(
        r'''<(?:script|img|link)\b[^>]*?(?:src|href)="([^"]*)"''',
      ).allMatches(html).map((match) => match.group(1)!).toSet();

      expect(
        loaded,
        unorderedEquals({
          '/static-pages/$bifrostStyleFile',
          '/static-pages/home.css',
          '/static-pages/home.js',
          '/favicon.png',
          '/favicon.svg',
        }),
      );
      // The design system's sheet first, so the page's rules read its variables.
      expect(
        html.indexOf('/static-pages/$bifrostStyleFile'),
        lessThan(html.indexOf('/static-pages/home.css')),
      );
      expect(html, isNot(contains('<style')));
      expect(html, isNot(contains(' style=')));
      expect(html, isNot(contains('<script>')));
      expect(html, isNot(matches(RegExp(r'\son[a-z]+='))));
    }
  });

  test('given the pages, when built, then the language switch links to /?lang=en and /?lang=pt-br and names each language in its own', () {
    for (final html in _build().values) {
      expect(_addresses(html), containsAll(['/?lang=en', '/?lang=pt-br']));
      expect(html, contains('>English<'));
      expect(html, contains('>Português<'));
    }
  });

  test('given the storage names the page script reads, when compared with the app, then they are the session store\'s entry and the language preference', () async {
    final storage = _RecordingStorage();
    await SecureSessionStore(storage).write(testSession());

    expect(
      sessionStorageEntry,
      '${const FlutterSecureStorage().webOptions.publicKey}.${storage.keys.single}',
    );
    expect(languageStorageEntry, languageKey);

    final script = File('tool/$homeScriptSource').readAsStringSync();
    expect(script, contains("'$sessionStorageEntry'"));
    expect(script, contains("'$languageStorageEntry'"));
  });

  test('given the app\'s own translation files, when built, then both pages are written', () {
    final pages = buildHomePages(
      english: _arb('app_en.arb'),
      portuguese: _arb('app_pt.arb'),
      docsUrl: _docs,
    );

    expect(pages.keys, unorderedEquals(['home.en.html', 'home.pt-br.html']));
  });

  test('given the pages, when built, then the brand shows the new mark, crisp at any size', () {
    for (final html in _build().values) {
      expect(
        html,
        contains('<img src="/favicon.svg" alt="" width="32" height="32">'),
      );
      expect(html, isNot(contains('Icon-192.png')));
    }
  });

  test('given the design system\'s style sheet, when built, then it holds Bifrost\'s variables, Moneta\'s accent and the Geist faces the page uses, from this origin', () {
    final sheet = buildBifrostStyle();

    expect(sheet, contains(bifrostCss));
    expect(sheet, contains(bifrostAccentCss['moneta']!));
    // The variables switch with the system's scheme; the page has no switch of its own.
    expect(sheet, contains('@media (prefers-color-scheme: dark)'));
    expect(geistFaces.keys, unorderedEquals([400, 600, 700, 800]));
    for (final MapEntry(key: weight, value: file) in geistFaces.entries) {
      expect(
        sheet,
        contains(
          '@font-face{font-family:"Geist";font-style:normal;font-weight:$weight;'
          'font-display:swap;src:url("/$geistFontFolder/$file") format("truetype")}',
        ),
      );
    }
    for (final url in RegExp(r'url\(([^)]*)\)').allMatches(sheet)) {
      expect(
        url.group(1),
        matches(RegExp(r'^"/[^/]')),
        reason: '${url.group(0)}',
      );
    }
    expect(sheet, isNot(contains('@import')));
  });

  test('given the page\'s own style sheet, when read, then its colours, sizes and type are Bifrost\'s variables and none of the old palette', () {
    final css = File('tool/$homeStyleSource').readAsStringSync();
    final sheet = buildBifrostStyle();

    for (final old in [
      '#1b6b4f',
      '#12503a',
      '#e6f2ec',
      '#17201c',
      '#4a5a53',
      '#d5e2db',
      '#f5f9f7',
    ]) {
      expect(css.toLowerCase(), isNot(contains(old)));
    }
    // No colour typed at all: every one is a variable that follows the scheme.
    expect(css, isNot(matches(RegExp(r'#[0-9a-fA-F]{3,8}\b'))));
    expect(css, isNot(matches(RegExp(r'\b(?:rgb|rgba|hsl|hsla)\('))));
    expect(css, contains('color-scheme: light dark'));
    expect(css, contains('var(--bf-font-sans)'));
    expect(css, contains('var(--bf-radius-pill)'));
    expect(css, contains('var(--bf-radius-card)'));
    expect(css, isNot(contains('@font-face')));
    expect(css, isNot(contains('url(')));
    final used = {
      ...RegExp(r'var\((--bf-[a-z0-9-]+)')
          .allMatches(css)
          .map((match) => match.group(1)!),
    };
    expect(used, isNotEmpty);
    for (final name in used) {
      expect(
        sheet,
        contains('$name:'),
        reason: '$name is used but the design system has no such variable',
      );
    }
  });

  test('given a web build without the Geist faces, when checked, then each missing file is named', () {
    final build = Directory.systemTemp.createTempSync('moneta-static-');
    addTearDown(() => build.deleteSync(recursive: true));

    expect(
      missingFontFiles(build.path),
      unorderedEquals([
        for (final file in geistFaces.values) '$geistFontFolder/$file',
      ]),
    );

    Directory('${build.path}/$geistFontFolder').createSync(recursive: true);
    for (final file in geistFaces.values) {
      File('${build.path}/$geistFontFolder/$file').writeAsStringSync('font');
    }
    expect(missingFontFiles(build.path), isEmpty);
  });

  test('given bifrost_ui\'s package, when read, then it declares every face the page loads, so the Flutter build serves it under its fonts folder', () {
    final config = jsonDecode(
      File('.dart_tool/package_config.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final package = (config['packages']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .singleWhere((entry) => entry['name'] == 'bifrost_ui');
    final root = Directory.fromUri(
      Directory('.dart_tool/').absolute.uri.resolve('${package['rootUri']}/'),
    ).path;
    final pubspec = File('$root/pubspec.yaml').readAsStringSync();

    // Flutter web copies a package's font asset `fonts/<file>` to `assets/packages/<package>/fonts/<file>`.
    expect(geistFontFolder, 'assets/packages/bifrost_ui/fonts');
    for (final MapEntry(key: weight, value: file) in geistFaces.entries) {
      expect(
        pubspec,
        matches(
          RegExp('- asset: fonts/${RegExp.escape(file)}\\s+weight: $weight'),
        ),
      );
      expect(File('$root/fonts/$file').existsSync(), isTrue, reason: file);
    }
  });
}
