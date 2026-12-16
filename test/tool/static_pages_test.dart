import 'dart:convert';
import 'dart:io';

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

  test('given the pages, when built, then they load only their own style sheet, script and icon, and nothing from another site', () {
    for (final html in _build().values) {
      final loaded = RegExp(
        r'''<(?:script|img|link)\b[^>]*?(?:src|href)="([^"]*)"''',
      ).allMatches(html).map((match) => match.group(1)!).toSet();

      expect(
        loaded,
        unorderedEquals({
          '/static-pages/home.css',
          '/static-pages/home.js',
          '/favicon.png',
          '/icons/Icon-192.png',
        }),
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
}
