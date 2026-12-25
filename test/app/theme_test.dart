import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/theme.dart';

void main() {
  test('given the light theme, when it is built, then it carries bifrost colours and the moneta accent', () {
    final theme = MonetaTheme.light();

    expect(theme.brightness, Brightness.light);
    expect(theme.extension<BifrostColors>(), isNotNull);
    expect(theme.colorScheme.primary, BifrostAccents.moneta.light);
  });

  test('given the dark theme, when it is built, then it carries bifrost colours and the moneta accent', () {
    final theme = MonetaTheme.dark();

    expect(theme.brightness, Brightness.dark);
    expect(theme.extension<BifrostColors>(), isNotNull);
    expect(theme.colorScheme.primary, BifrostAccents.moneta.dark);
  });
}
