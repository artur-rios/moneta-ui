import 'package:bifrost_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_api.dart';
import '../support/pump_app.dart';
import '../support/screen_fixtures.dart';

void main() {
  // The app's own typefaces, so that text is as wide as the app draws it: the test font's square glyphs would
  // overflow where Geist does not, and fit where it would not. Loaded in this file's isolate only.
  setUpAll(loadBifrostFonts);

  for (final locale in const [Locale('en', 'US'), Locale('pt', 'BR')]) {
    for (final screen in [...mainScreens, ...extraScreens]) {
      testWidgets(
        'given the ${screen.name} screen in ${locale.languageCode}, when drawn in a 360 by 760 window, then nothing overflows or throws',
        (tester) async {
          await pumpApp(
            tester,
            screen.api(),
            at: screen.at,
            session: screen.session,
            locale: locale,
            customerStore: screen.customer
                ? MemoryCustomerSessionStore(testCustomerSession())
                : null,
            overrides: [placeholderCardFields],
            size: const Size(360, 760),
          );
          await screen.act?.call(tester);

          final thrown = tester.takeException();
          expect(thrown, isNull, reason: '$thrown');
        },
      );
    }
  }
}
