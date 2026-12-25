import 'dart:convert';
import 'dart:io';

import 'src/static_pages.dart';

/// Writes the public home page (IR-28) into the web build: `home.en.html` and `home.pt-br.html`, with their
/// `bifrost.css` (the design system's variables, Moneta's accent and the Geist faces), `home.css` and `home.js`, in
/// `<directory>/static-pages/`, which `docker/nginx.conf` serves at `/`.
///
/// Run from the repository root, after `flutter build web`:
///
/// ```
/// dart run tool/build_static_pages.dart [<directory>] [<docs-url>]
/// ```
///
/// The defaults are `build/web` and `https://docs.artur-rios.tech/moneta-docs`, the documentation site (the image's
/// `MONETA_DOCS_URL`). The words come from `l10n/app_en.arb` and `l10n/app_pt.arb`, the app's own, so the page and
/// the app can't drift apart; a word missing from either stops the build, and so does a Geist face missing from the
/// Flutter build's `assets/packages/bifrost_ui/fonts/`, where the page loads it from. `static-pages/` is emptied first.
void main(List<String> arguments) {
  final directory = arguments.isNotEmpty ? arguments[0] : 'build/web';
  final docsUrl = arguments.length > 1
      ? arguments[1]
      : 'https://docs.artur-rios.tech/moneta-docs';

  if (!File('$directory/index.html').existsSync()) {
    stderr.writeln(
      'tool/build_static_pages.dart: $directory/index.html is missing; run flutter build web first',
    );
    exitCode = 2;
    return;
  }

  final missingFonts = missingFontFiles(directory);
  if (missingFonts.isNotEmpty) {
    stderr.writeln(
      'tool/build_static_pages.dart: the page loads these fonts, missing from $directory: ${missingFonts.join(', ')}',
    );
    exitCode = 2;
    return;
  }

  final Map<String, String> pages;
  try {
    pages = buildHomePages(
      english: _arb('l10n/app_en.arb'),
      portuguese: _arb('l10n/app_pt.arb'),
      docsUrl: docsUrl,
    );
  } on ArgumentError catch (error) {
    stderr.writeln('tool/build_static_pages.dart: ${error.message}');
    exitCode = 2;
    return;
  } on FormatException catch (error) {
    stderr.writeln('tool/build_static_pages.dart: ${error.message}');
    exitCode = 2;
    return;
  }

  final target = Directory('$directory/$staticPagesFolder');
  if (target.existsSync()) {
    target.deleteSync(recursive: true);
  }
  target.createSync(recursive: true);

  for (final MapEntry(key: name, value: html) in pages.entries) {
    File('${target.path}/$name').writeAsStringSync(html);
  }
  File('tool/$homeScriptSource').copySync('${target.path}/home.js');
  File('tool/$homeStyleSource').copySync('${target.path}/home.css');
  File('${target.path}/$bifrostStyleFile')
      .writeAsStringSync(buildBifrostStyle());

  stdout.writeln(
    'wrote ${pages.length} pages, home.js, home.css and $bifrostStyleFile to ${target.path}',
  );
}

Map<String, Object?> _arb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
