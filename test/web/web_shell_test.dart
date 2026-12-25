import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/icon_fingerprints.dart';

/// The web shell (`web/index.html`), its manifest and the logo files. The
/// manifest's description mentions Pix on purpose and the shell's does not, so
/// the two are not compared.
void main() {
  final shell = File('web/index.html').readAsStringSync();
  final manifest = jsonDecode(
    File('web/manifest.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('given the manifest, when read, then its colours are the logo tile', () {
    expect(manifest['background_color'], '#0a0a0a');
    expect(manifest['theme_color'], '#0a0a0a');
  });

  test('given the shell, when read, then it links the svg, the 32 px png and the apple touch icon', () {
    expect(
      shell,
      contains('rel="icon" type="image/svg+xml" href="favicon.svg"'),
    );
    expect(
      shell,
      contains('rel="icon" type="image/png" sizes="32x32" href="favicon.png"'),
    );
    expect(
      shell,
      contains('rel="apple-touch-icon" href="apple-touch-icon.png"'),
    );
    expect(File('web/apple-touch-icon.png').existsSync(), isTrue);
  });

  test(
    'given the shell, when read, then it names a theme colour for each scheme',
    () {
      expect(
        shell,
        contains(
          '<meta name="theme-color" content="#ffffff" '
          'media="(prefers-color-scheme: light)">',
        ),
      );
      expect(
        shell,
        contains(
          '<meta name="theme-color" content="#121212" '
          'media="(prefers-color-scheme: dark)">',
        ),
      );
      expect(RegExp('name="theme-color"').allMatches(shell), hasLength(2));
    },
  );

  test('given the shell, when read, then it keeps what loads the app', () {
    expect(shell, contains('<base href="\$FLUTTER_BASE_HREF">'));
    expect(shell, contains('<script src="flutter_bootstrap.js" async>'));
    expect(shell, isNot(contains('<style')));
    expect(RegExp(r'<script(?![^>]* src=)').hasMatch(shell), isFalse);
  });

  test('given the logo files, when read, then each is the pinned logo', () {
    expect(iconFingerprints.keys, unorderedEquals(iconPaths()));
    final dist = Directory('../bifrost/logos/moneta/dist');
    for (final entry in iconFingerprints.entries) {
      final file = File(entry.key);
      expect(file.existsSync(), isTrue, reason: entry.key);
      final bytes = file.readAsBytesSync();
      expect(bytes.length, entry.value.length, reason: entry.key);
      expect(fingerprint(bytes), entry.value.fnv, reason: entry.key);

      // And, when the design system's checkout sits beside this one, its own
      final relative = entry.key.startsWith('web/')
          ? 'web/${entry.key.substring(4)}'
          : 'flutter/${entry.key.substring('assets/brand/'.length)}';
      final source = File('${dist.path}/$relative');
      if (source.existsSync()) {
        expect(bytes, source.readAsBytesSync(), reason: entry.key);
      }
    }
  });

  test('given the manifest, when read, then each icon is a file of the size it states', () {
    final icons = (manifest['icons'] as List).cast<Map<String, dynamic>>();
    expect(icons, isNotEmpty);
    for (final icon in icons) {
      final file = File('web/${icon['src']}');
      expect(file.existsSync(), isTrue, reason: '${icon['src']}');
      final (width, height) = pngSize(file.readAsBytesSync());
      expect(icon['sizes'], '${width}x$height', reason: '${icon['src']}');
    }
  });
}
