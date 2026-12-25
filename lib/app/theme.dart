import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Moneta's theme: Bifrost's, in Moneta's accent, in light and dark.
abstract final class MonetaTheme {
  static ThemeData light() => BifrostTheme.light(accent: BifrostAccents.moneta);

  static ThemeData dark() => BifrostTheme.dark(accent: BifrostAccents.moneta);
}
