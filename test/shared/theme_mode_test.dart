import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/app.dart';
import 'package:moneta_ui/app/router.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/theme_mode.dart';

ProviderContainer _container([MemoryPreferences? preferences]) {
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(preferences ?? MemoryPreferences()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

MemoryPreferences _stored(String value) {
  final preferences = MemoryPreferences();
  unawaited(preferences.write(themeModeKey, value));
  return preferences;
}

void main() {
  test('given nothing stored, when the app starts, then the theme follows the system', () {
    expect(_container().read(themeModeProvider), ThemeMode.system);
  });

  test('given dark stored, when the app starts, then it starts dark', () {
    final preferences = _stored('dark');

    expect(_container(preferences).read(themeModeProvider), ThemeMode.dark);
  });

  test('given light stored, when the app starts, then it starts light', () {
    final preferences = _stored('light');

    expect(_container(preferences).read(themeModeProvider), ThemeMode.light);
  });

  test('given an unknown value stored, when the app starts, then it follows the system', () {
    final preferences = _stored('sepia');

    expect(_container(preferences).read(themeModeProvider), ThemeMode.system);
  });

  test(
    'given the system theme, when light is chosen, then it is kept as light',
    () async {
      final preferences = MemoryPreferences();
      final container = _container(preferences);

      await container.read(themeModeProvider.notifier).choose(ThemeMode.light);

      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(preferences.read(themeModeKey), 'light');
    },
  );

  test(
    'given dark chosen, when system is chosen, then it is kept as system',
    () async {
      final preferences = MemoryPreferences();
      final container = _container(preferences);
      await container.read(themeModeProvider.notifier).choose(ThemeMode.dark);

      await container.read(themeModeProvider.notifier).choose(ThemeMode.system);

      expect(preferences.read(themeModeKey), 'system');
    },
  );

  test('given the browser store, then the theme key is one it reads', () {
    expect(SharedPreferencesStore.keys, contains(themeModeKey));
  });

  testWidgets(
    'given dark chosen, when the app is built, then its MaterialApp is dark',
    (tester) async {
      final container = ProviderContainer(
        overrides: [initialLocationProvider.overrideWithValue('/nowhere')],
      );
      addTearDown(container.dispose);
      await container.read(themeModeProvider.notifier).choose(ThemeMode.dark);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MonetaApp(),
        ),
      );
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    },
  );
}
