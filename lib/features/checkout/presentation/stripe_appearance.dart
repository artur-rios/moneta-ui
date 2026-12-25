import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

/// The typeface inside Stripe's frame: the system's. Geist would have to be served to Stripe's frame, on Stripe's
/// own address, with a header the page's server does not send.
const stripeFontFamily =
    '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif';

/// A field's outline, as the theme draws it: one logical pixel.
const double _hairline = 1;

/// Stripe's Appearance object for the Payment Element in [theme] (Stripe's `elements({appearance})`): its night theme
/// in dark and its default one in light, with the colours, the corner radius, the spacing unit and the body size of
/// the page's tokens, so that the card fields look like the page's own.
///
/// Stripe reads colours as CSS: each is given as `#rrggbb`, and one with transparency is laid over the page's
/// background first, so Stripe draws what the page would.
Map<String, Object?> stripeAppearance(ThemeData theme) {
  final colors = theme.extension<BifrostColors>()!;
  String css(Color color) => _hex(Color.alphaBlend(color, colors.background));
  final accent = css(colors.accent);
  final body =
      theme.textTheme.bodyMedium?.fontSize ?? BifrostTypeScale.body.size;

  return {
    'theme': theme.brightness == Brightness.dark ? 'night' : 'stripe',
    'variables': {
      'colorPrimary': accent,
      'colorBackground': css(colors.background),
      'colorText': css(colors.text),
      'colorTextSecondary': css(colors.muted),
      'colorDanger': css(colors.error),
      'borderRadius': _px(BifrostRadius.field),
      'spacingUnit': _px(BifrostSpace.s4),
      'fontFamily': stripeFontFamily,
      'fontSizeBase': _px(body),
    },
    'rules': {
      '.Input': {
        'border': '${_px(_hairline)} solid ${css(colors.fieldBorder)}',
        'boxShadow': 'none',
      },
      // The theme's focused field: an accent outline as wide as the focus ring.
      '.Input:focus': {
        'borderColor': accent,
        'boxShadow': '0 0 0 ${_px(BifrostSizes.focusRing - _hairline)} $accent',
      },
      '.Label': {'color': css(colors.muted)},
    },
  };
}

/// An opaque [color] as `#rrggbb`.
String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// [value] logical pixels as CSS pixels, without a fraction when it has none.
String _px(double value) =>
    value == value.roundToDouble() ? '${value.round()}px' : '${value}px';
