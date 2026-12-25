// Writes the appearance the checkout gives Stripe's Payment Element, in both
// themes, as JSON, for a page outside the app that mounts the real Element
// with it (Stripe's frame cannot be drawn by `flutter test`):
//
//   flutter test tool/screenshots/stripe_appearance_json_test.dart
//
// The files are `build/stripe-appearance-light.json` and `-dark.json`, beside
// the page's own background and text colours (`page`), which the page outside
// the app paints itself with. It asserts nothing about the look.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/features/checkout/presentation/stripe_appearance.dart';

void main() {
  for (final (name, theme) in [
    ('light', MonetaTheme.light()),
    ('dark', MonetaTheme.dark()),
  ]) {
    test('the $name appearance', () {
      final appearance = stripeAppearance(theme);
      final variables = appearance['variables']! as Map<String, Object?>;
      final file = File('build/stripe-appearance-$name.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert({
            'appearance': appearance,
            'page': {
              'background': variables['colorBackground'],
              'text': variables['colorText'],
            },
          }),
        );

      expect(file.existsSync(), isTrue);
    });
  }
}
