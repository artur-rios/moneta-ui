import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/features/checkout/presentation/stripe_appearance.dart';

/// [color] as CSS writes an opaque colour, worked out here apart from the code under test.
String _css(Color color) {
  String channel(double value) =>
      (value * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${channel(color.r)}${channel(color.g)}${channel(color.b)}';
}

Map<String, Object?> _variables(Map<String, Object?> appearance) =>
    appearance['variables']! as Map<String, Object?>;

Map<String, Object?> _rule(Map<String, Object?> appearance, String name) =>
    (appearance['rules']! as Map<String, Object?>)[name]!
        as Map<String, Object?>;

/// Every colour the appearance names: the variables that are colours and the colours inside the rules.
Iterable<String> _colours(Map<String, Object?> appearance) sync* {
  final pattern = RegExp('#[^ ;,)]*');
  for (final MapEntry(:key, :value) in _variables(appearance).entries) {
    if (key.startsWith('color')) {
      yield value! as String;
    }
  }
  for (final rule in (appearance['rules']! as Map<String, Object?>).values) {
    for (final value in (rule! as Map<String, Object?>).values) {
      yield* pattern.allMatches(value! as String).map((match) => match[0]!);
    }
  }
}

void main() {
  for (final (name, theme, stripeTheme) in [
    ('light', MonetaTheme.light(), 'stripe'),
    ('dark', MonetaTheme.dark(), 'night'),
  ]) {
    test(
      "given the $name theme, when Stripe's appearance is made, then it is Stripe's $stripeTheme theme in the $name tokens",
      () {
        final colors = theme.extension<BifrostColors>()!;

        final appearance = stripeAppearance(theme);

        expect(appearance['theme'], stripeTheme);
        final variables = _variables(appearance);
        expect(variables['colorPrimary'], _css(colors.accent));
        expect(variables['colorBackground'], _css(colors.background));
        expect(variables['colorText'], _css(colors.text));
        expect(variables['colorTextSecondary'], _css(colors.muted));
        expect(variables['colorDanger'], _css(colors.error));
        expect(variables['borderRadius'], '${BifrostRadius.field.round()}px');
        expect(variables['spacingUnit'], '${BifrostSpace.s4.round()}px');
        expect(
          variables['fontSizeBase'],
          '${theme.textTheme.bodyMedium!.fontSize!.round()}px',
        );
        expect(variables['fontFamily'], isNot(contains('Geist')));
        expect(variables['fontFamily'], endsWith('sans-serif'));

        final input = _rule(appearance, '.Input');
        expect(input['border'], '1px solid ${_css(colors.fieldBorder)}');
        expect(input['boxShadow'], 'none');
        expect(
          _rule(appearance, '.Input:focus')['borderColor'],
          _css(colors.accent),
        );
        expect(_rule(appearance, '.Label')['color'], _css(colors.muted));
      },
    );

    test(
      'given the $name theme, when its appearance is made, then every colour is a 7-character hex',
      () {
        final colours = _colours(stripeAppearance(theme)).toList();

        expect(colours, isNotEmpty);
        for (final colour in colours) {
          expect(colour, matches(RegExp(r'^#[0-9a-f]{6}$')));
        }
      },
    );
  }

  test('given a theme whose muted text is translucent, when its appearance is made, then the colour is composited over the background', () {
    final theme = MonetaTheme.light();
    final colors = theme.extension<BifrostColors>()!;
    final translucent = colors.text.withValues(alpha: 0.5);
    final tinted = theme.copyWith(
      extensions: [colors.copyWith(muted: translucent)],
    );

    final appearance = stripeAppearance(tinted);

    expect(
      _variables(appearance)['colorTextSecondary'],
      _css(Color.alphaBlend(translucent, colors.background)),
    );
    expect(
      _variables(appearance)['colorTextSecondary'],
      isNot(_css(translucent.withValues(alpha: 1))),
    );
  });
}
