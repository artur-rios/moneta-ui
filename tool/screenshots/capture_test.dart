// Captures the application's main screens, in both themes and three window
// sizes, and six more of the seller's pages, the two platform pages and the
// product form at the narrowest and the widest (under `extra/`), as PNG files:
//
//   flutter test tool/screenshots/capture_test.dart --dart-define=SHOTS=before
//
// The files are written to `build/screenshots/<SHOTS>/` (see `capture`), and
// whatever a screen throws while it is drawn is listed in `exceptions.txt`
// there. It lives outside `test/` on purpose: the normal run does not pick it
// up, and it asserts nothing about the look.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/support/fake_api.dart';
import '../../test/support/pump_app.dart';
import '../../test/support/screen_fixtures.dart';
import 'screenshot_support.dart';

const List<Size> _sizes = <Size>[
  Size(360, 760),
  Size(768, 1024),
  Size(1440, 900),
];

const List<(String, Brightness)> _themes = <(String, Brightness)>[
  ('light', Brightness.light),
  ('dark', Brightness.dark),
];

void main() {
  setUpAll(() async {
    // The debug banner is not part of what the app looks like.
    WidgetsApp.debugAllowBannerOverride = false;
    await loadScreenshotFonts();
    clearRecordedExceptions();
  });
  tearDownAll(reportRecordedExceptions);

  for (final screen in mainScreens) {
    for (final (themeName, brightness) in _themes) {
      for (final size in _sizes) {
        _shoot(screen, screen.name, themeName, brightness, size);
      }
    }
  }
  // The other seller pages, at a phone's and a desktop's width.
  for (final screen in extraScreens) {
    for (final (themeName, brightness) in _themes) {
      for (final size in [_sizes.first, _sizes.last]) {
        _shoot(screen, 'extra/${screen.name}', themeName, brightness, size);
      }
    }
  }
}

/// Draws [screen] in the theme and window size and writes it under [name].
void _shoot(
  Screen screen,
  String name,
  String themeName,
  Brightness brightness,
  Size size,
) {
  testWidgets('$name $themeName ${size.width.round()}', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpApp(
      tester,
      screen.api(),
      at: screen.at,
      session: screen.session,
      customerStore: screen.customer
          ? MemoryCustomerSessionStore(testCustomerSession())
          : null,
      overrides: [placeholderCardFields],
      size: size,
    );
    await screen.act?.call(tester);

    recordExceptions(tester, name);
    await capture(tester, name);
  });
}
