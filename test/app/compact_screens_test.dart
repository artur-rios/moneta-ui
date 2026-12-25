import 'package:bifrost_ui/testing.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_api.dart';
import '../support/pump_app.dart';
import '../support/screen_fixtures.dart';

/// Texts that are cut short by design, matched against the whole text, each with why. None is today: an API key's
/// prefix, an address or an e-mail in a list row wraps whole. Add one only with the reason it may lose its end.
final List<(RegExp, String)> _cutByDesign = <(RegExp, String)>[];

/// Every text on screen that ran past its line limit, and is not cut by design.
List<String> _cut(WidgetTester tester) => [
  for (final paragraph in tester.allRenderObjects.whereType<RenderParagraph>())
    if (paragraph.didExceedMaxLines)
      if (paragraph.text.toPlainText() case final text
          when !_cutByDesign.any((entry) => entry.$1.hasMatch(text)))
        text,
];

void main() {
  // The app's own typefaces, so that text is as wide as the app draws it: the test font's square glyphs would
  // overflow where Geist does not, and fit where it would not. Loaded in this file's isolate only.
  setUpAll(loadBifrostFonts);

  for (final locale in const [Locale('en', 'US'), Locale('pt', 'BR')]) {
    for (final screen in [...mainScreens, ...extraScreens]) {
      testWidgets(
        'given the ${screen.name} screen in ${locale.languageCode}, when drawn in a 360 by 760 window, then nothing overflows, throws or is cut short',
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
          expect(
            _cut(tester),
            isEmpty,
            reason: 'texts cut short by their line limit',
          );
        },
      );
    }
  }
}
