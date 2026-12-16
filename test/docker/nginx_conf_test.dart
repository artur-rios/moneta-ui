import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _configuration = File('docker/nginx.conf').readAsStringSync();

/// Each `location` block's `add_header` lines, as `{location: {header: value}}`. moneta's locations hold no nested
/// blocks, so a block ends at its first `}`.
Map<String, Map<String, String>> _locations() => {
  for (final block in RegExp(
    r'location\s+([^{]+?)\s*\{([^}]*)\}',
  ).allMatches(_configuration))
    'location ${block.group(1)!}': {
      for (final header in RegExp(
        r'add_header\s+(\S+)\s+("[^"]*"|\S+)\s+always;',
      ).allMatches(block.group(2)!))
        header.group(1)!: header.group(2)!,
    },
};

/// The home page's language map, evaluated as nginx does: its regular expressions in the order they appear, the
/// first that matches wins (`~*` ignoring case), the default otherwise.
String _homeDocument({String lang = '', String acceptLanguage = ''}) {
  final body = RegExp(
    r'map\s+"\$arg_lang\|\$http_accept_language"\s+\$moneta_home_document\s*\{([^}]*)\}',
  ).firstMatch(_configuration)!.group(1)!;
  final entries = RegExp(r'^\s*("[^"]*"|\S+)\s+("[^"]*"|\S+);', multiLine: true)
      .allMatches(body)
      .map((entry) => (unquote(entry.group(1)!), unquote(entry.group(2)!)));
  final subject = '$lang|$acceptLanguage';
  for (final (key, value) in entries) {
    if (key.startsWith('~')) {
      final ignoreCase = key.startsWith('~*');
      final pattern = key.substring(ignoreCase ? 2 : 1);
      if (RegExp(pattern, caseSensitive: !ignoreCase).hasMatch(subject)) {
        return value;
      }
    }
  }
  return entries.firstWhere((entry) => entry.$1 == 'default').$2;
}

String unquote(String text) =>
    text.startsWith('"') ? text.substring(1, text.length - 1) : text;

const _english = '/static-pages/home.en.html';
const _portuguese = '/static-pages/home.pt-br.html';

void main() {
  const fallback = 'location /';
  const home = 'location = /';
  const index = 'location = /index.html';
  const files = r'location ~ \.[^/]*$';

  test('given the configuration, when read, then / and /index.html have their own locations', () {
    expect(_locations().keys, containsAll([fallback, home, index, files]));
    expect(
      _configuration,
      matches(RegExp(r'location = /index\.html \{\s*return 302 /;\s*\}')),
    );
    expect(
      _configuration,
      matches(
        RegExp(r'location = / \{[^}]*try_files \$moneta_home_document =404;'),
      ),
    );
  });

  test('given every page location, when read, then it sends the fallback\'s headers with the same values', () {
    final locations = _locations();
    final theirs = locations[fallback]!;
    expect(
      theirs.keys,
      containsAll([
        'Cache-Control',
        'X-Content-Type-Options',
        'Referrer-Policy',
        'X-Frame-Options',
        'Content-Security-Policy',
      ]),
    );
    for (final location in [home, files]) {
      final ours = locations[location]!;
      for (final MapEntry(key: header, value: value) in theirs.entries) {
        expect(ours[header], value, reason: '$location: $header');
      }
    }
  });

  test('given the home page, when read, then it says its content depends on the browser\'s language', () {
    expect(_locations()[home]!['Vary'], '"Accept-Language"');
  });

  for (final (lang, acceptLanguage, expected) in [
    ('', 'en-US,en;q=0.9', _english),
    ('', 'pt-BR,pt;q=0.9', _portuguese),
    ('', 'es,pt-BR;q=0.8', _portuguese),
    ('', 'es-ES, PT;q=0.8', _portuguese),
    ('', 'de', _english),
    ('', 'en,pt-BR', _english),
    ('', 'en-GB,pt', _english),
    ('', 'ptx,pt-BR', _portuguese),
    ('', 'es, en, pt', _english),
    ('', 'de, en-US, pt-BR', _english),
    ('', 'fr, EN;q=0.9, pt;q=0.8', _english),
    ('', ' en, pt', _english),
    ('', '', _english),
    ('pt-br', 'en-US', _portuguese),
    ('PT-BR', '', _portuguese),
    ('en', 'pt-BR', _english),
    ('xx', 'pt-BR', _portuguese),
    ('xx', 'de', _english),
  ]) {
    test(
      'given ?lang=$lang and Accept-Language "$acceptLanguage", when / is served, then it is $expected',
      () {
        expect(
          _homeDocument(lang: lang, acceptLanguage: acceptLanguage),
          expected,
        );
      },
    );
  }
}
