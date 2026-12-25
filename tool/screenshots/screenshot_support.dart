import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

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
/// Every family of the application's `FontManifest.json` is loaded (the
/// Material icons and whatever the app bundles), and Roboto comes from the
/// Flutter SDK's cache, which text styles that name no family fall back to.
/// Call it once, before the first frame.
Future<void> loadScreenshotFonts() async {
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

/// Writes what the pumped window shows to
/// `build/screenshots/<set>/<name>_<theme>_<width>.png`, at one pixel per
/// logical pixel. The theme is the one the app resolved for itself, and the
/// width is the window's.
Future<void> capture(WidgetTester tester, String name) async {
  await _settleImages(tester);
  final view = tester.view;
  final size = view.physicalSize / view.devicePixelRatio;
  final navigator = find.descendant(
    of: find.byType(MaterialApp),
    matching: find.byType(Navigator),
  );
  final brightness = Theme.of(tester.element(navigator.first)).brightness;
  final theme = brightness == Brightness.dark ? 'dark' : 'light';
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

/// Records what the screen threw while it was drawn (a layout overflow, say)
/// in `build/screenshots/<set>/exceptions.txt`, one line per exception, so
/// the capture still happens and the fault is listed.
void recordExceptions(WidgetTester tester, String name) {
  final view = tester.view;
  final width = (view.physicalSize / view.devicePixelRatio).width.round();
  final theme = tester.platformDispatcher.platformBrightness == Brightness.dark
      ? 'dark'
      : 'light';
  final file = File('build/screenshots/$screenshotSet/exceptions.txt');
  Object? thrown;

  while ((thrown = tester.takeException()) != null) {
    final text = thrown.toString().split('\n').first;
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${name}_${theme}_$width: $text\n',
      mode: FileMode.append,
    );
  }
}
