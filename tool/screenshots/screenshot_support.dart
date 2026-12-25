import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bifrost_ui/testing.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Which set of screenshots a run writes: `--dart-define=SHOTS=<set>`, and
/// `after` when the flag is absent.
const String screenshotSet = String.fromEnvironment(
  'SHOTS',
  defaultValue: 'after',
);

/// Loads the fonts a screenshot needs, so text is drawn with letters and
/// icons with glyphs instead of the test engine's boxes.
///
/// Bifrost's fonts (Geist and JetBrains Mono) come from `loadBifrostFonts`,
/// every other family of the application's `FontManifest.json` is loaded (the
/// Material icons and whatever the app bundles), and Roboto comes from the
/// Flutter SDK's cache, which text styles that name no family fall back to.
/// Call it once, before the first frame.
Future<void> loadScreenshotFonts() async {
  await loadBifrostFonts();
  await _loadManifestFonts();
  await _loadRoboto();
}

Future<void> _loadManifestFonts() async {
  final manifest = await rootBundle.loadString('FontManifest.json');
  final families = jsonDecode(manifest) as List<dynamic>;

  for (final family in families) {
    final entry = family as Map<String, dynamic>;
    final loader = FontLoader(entry['family'] as String);

    for (final font in entry['fonts'] as List<dynamic>) {
      final asset = (font as Map<String, dynamic>)['asset'] as String;
      loader.addFont(rootBundle.load(asset));
    }

    await loader.load();
  }
}

Future<void> _loadRoboto() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/sdk/flutter';
  final directory = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');

  for (final weight in <String>['Regular', 'Medium', 'Bold']) {
    final file = File('$directory/Roboto-$weight.ttf');

    if (!file.existsSync()) {
      throw StateError('The font ${file.path} is missing.');
    }

    loader.addFont(
      Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync())),
    );
  }

  await loader.load();
}

/// Gives the images on screen the real time they need to load and decode,
/// which `pumpAndSettle` does not wait for.
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

/// The name a theme goes by in a capture's file and in a recorded exception.
String _themeName(Brightness brightness) =>
    brightness == Brightness.dark ? 'dark' : 'light';

/// Writes what the pumped window shows to
/// `build/screenshots/<set>/<name>_<theme>_<width>.png`, at one pixel per
/// logical pixel. The theme is the one the app resolved for itself, and the
/// width is the window's.
Future<void> capture(WidgetTester tester, String name) async {
  await _settleImages(tester);
  final view = tester.view;
  final size = view.physicalSize / view.devicePixelRatio;
  // The brightness the app resolved for itself, read where the screen is
  // drawn: the context at the end of the tree's first-child chain, which is
  // under the app's Theme whatever the widgets in between are.
  Element leaf = tester.binding.rootElement!;
  var more = true;
  while (more) {
    more = false;
    leaf.visitChildren((child) {
      if (!more) {
        leaf = child;
        more = true;
      }
    });
  }
  final resolved = Theme.of(leaf).brightness;
  final asked = tester.platformDispatcher.platformBrightness;
  if (resolved != asked) {
    throw StateError(
      'The capture "$name" asked for the ${_themeName(asked)} theme (the '
      "platform brightness the test set), but the app's tree resolved the "
      '${_themeName(resolved)} one, so it would be written under the wrong '
      'name.',
    );
  }
  final theme = _themeName(resolved);
  final file = File(
    'build/screenshots/$screenshotSet/'
    '${name}_${theme}_${size.width.round()}.png',
  );

  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;

  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size, pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    file.parent.createSync(recursive: true);
    if (bytes == null) {
      throw StateError('Encoding ${file.path} as a PNG gave no bytes.');
    }

    file.writeAsBytesSync(bytes.buffer.asUint8List());
  });
}

int _recorded = 0;

File get _exceptionsFile =>
    File('build/screenshots/$screenshotSet/exceptions.txt');

/// Deletes the set's `exceptions.txt`, so an old run's is never mistaken for
/// this one's. Call it at the start of a run.
void clearRecordedExceptions() {
  _recorded = 0;
  if (_exceptionsFile.existsSync()) {
    _exceptionsFile.deleteSync();
  }
}

/// Records what the screen threw while it was drawn (a layout overflow, say)
/// in `build/screenshots/<set>/exceptions.txt`: the exception's first line
/// and, for an overflow, the line describing the widget that overflowed. The
/// capture still happens, so the fault is listed and drawn.
void recordExceptions(WidgetTester tester, String name) {
  final view = tester.view;
  final width = (view.physicalSize / view.devicePixelRatio).width.round();
  final theme = _themeName(tester.platformDispatcher.platformBrightness);
  Object? thrown;

  while ((thrown = tester.takeException()) != null) {
    final lines = thrown.toString().split('\n');
    final buffer = StringBuffer('${name}_${theme}_$width: ${lines.first}');
    final marker = lines.indexWhere(
      (line) => line.contains('error-causing widget was'),
    );

    if (marker >= 0 && marker + 1 < lines.length) {
      buffer.write(' | ${lines[marker + 1].trim()}');
    }

    _exceptionsFile.parent.createSync(recursive: true);
    _exceptionsFile.writeAsStringSync('$buffer\n', mode: FileMode.append);
    _recorded++;
  }
}

/// Says loudly, at the end of a run, how many exceptions screens threw and
/// where they are listed. It does not fail the run: the "before" set exists to
/// show the faults the app has, and every other capture is written anyway.
void reportRecordedExceptions() {
  if (_recorded > 0) {
    // ignore: avoid_print
    print(
      '!!! $_recorded exception(s) thrown by screens while they were drawn: '
      '${_exceptionsFile.absolute.path}',
    );
  }
}
