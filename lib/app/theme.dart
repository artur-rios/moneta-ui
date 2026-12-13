import 'package:material_ui/material_ui.dart';

/// Moneta's Material 3 theme, from one seed colour, in light and dark.
abstract final class MonetaTheme {
  static const Color _seed = Color(0xFF1B6B4F);

  static ThemeData light() =>
      ThemeData(colorSchemeSeed: _seed, brightness: Brightness.light);

  static ThemeData dark() =>
      ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark);
}
