import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/l10n/app_localizations.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/theme_mode.dart';
import 'package:moneta_ui/shared/theme_mode_button.dart';

/// An app that draws in the chosen mode, as MonetaApp does, with the button on its page.
class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    theme: MonetaTheme.light(),
    darkTheme: MonetaTheme.dark(),
    themeMode: ref.watch(themeModeProvider),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(body: Center(child: ThemeModeButton())),
  );
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  MemoryPreferences? preferences,
}) async {
  final container = ProviderContainer(
    overrides: [
      preferencesProvider.overrideWithValue(preferences ?? MemoryPreferences()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const _App()),
  );
  await tester.pumpAndSettle();
  return container;
}

MemoryPreferences _stored(String mode) {
  final preferences = MemoryPreferences();
  unawaited(preferences.write(themeModeKey, mode));
  return preferences;
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('theme-mode')));
  await tester.pumpAndSettle();
}

IconData? _glyphIn(WidgetTester tester, Finder finder) => tester
    .widget<Icon>(
      find.descendant(of: finder, matching: find.byType(Icon)).first,
    )
    .icon;

void main() {
  testWidgets(
    'given the system mode, when the button is drawn, then it shows the automatic glyph, is named Theme and holds no menu',
    (tester) async {
      await _pump(tester);

      final button = find.byKey(const Key('theme-mode'));
      expect(_glyphIn(tester, button), Icons.brightness_auto);
      expect(find.byTooltip('Theme'), findsOneWidget);
      expect(
        tester.getSemantics(button),
        isSemantics(tooltip: 'Theme', isButton: true),
      );
      // A closed menu puts none of its items in the tree.
      expect(find.byType(MenuItemButton), findsNothing);
    },
  );

  testWidgets(
    'given the dark mode, when the button is drawn, then it shows the dark glyph',
    (tester) async {
      await _pump(tester, preferences: _stored('dark'));

      expect(
        _glyphIn(tester, find.byKey(const Key('theme-mode'))),
        Icons.dark_mode,
      );
    },
  );

  testWidgets(
    'given the button, when it is laid out, then its target is at least 48 square',
    (tester) async {
      await _pump(tester);

      final size = tester.getSize(find.byKey(const Key('theme-mode')));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    },
  );

  testWidgets(
    'given the system mode, when Dark is chosen in the menu, then the mode is kept and the app turns dark',
    (tester) async {
      final preferences = MemoryPreferences();
      final container = await _pump(tester, preferences: preferences);

      await _open(tester);
      await tester.tap(find.byKey(const Key('theme-mode-dark')));
      await tester.pumpAndSettle();

      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(preferences.read(themeModeKey), 'dark');
      expect(
        Theme.of(tester.element(find.byKey(const Key('theme-mode'))))
            .brightness,
        Brightness.dark,
      );
      expect(find.byType(MenuItemButton), findsNothing);
    },
  );

  testWidgets(
    'given the light mode, when the menu opens, then Light is the checked entry with the filled glyph',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, preferences: _stored('light'));

      await _open(tester);

      final entries = {
        'theme-mode-system': (
          Icons.brightness_auto,
          Icons.brightness_auto_outlined,
        ),
        'theme-mode-light': (Icons.light_mode, Icons.light_mode_outlined),
        'theme-mode-dark': (Icons.dark_mode, Icons.dark_mode_outlined),
      };
      for (final MapEntry(key: key, value: (filled, outlined))
          in entries.entries) {
        final entry = find.byKey(Key(key));
        final current = key == 'theme-mode-light';
        expect(entry, findsOneWidget, reason: key);
        expect(
          _glyphIn(tester, entry),
          current ? filled : outlined,
          reason: key,
        );
        expect(
          find.descendant(of: entry, matching: find.byIcon(Icons.check)),
          current ? findsOneWidget : findsNothing,
          reason: key,
        );
        expect(
          tester.getSemantics(entry),
          isSemantics(hasCheckedState: true, isChecked: current),
          reason: key,
        );
      }
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      handle.dispose();
    },
  );

  test('given both languages, when the theme strings are read, then each has its own', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final pt = lookupAppLocalizations(const Locale('pt'));

    expect(
      [
        en.themeModeTooltip,
        en.themeModeSystem,
        en.themeModeLight,
        en.themeModeDark,
      ],
      ['Theme', 'System', 'Light', 'Dark'],
    );
    expect(
      [
        pt.themeModeTooltip,
        pt.themeModeSystem,
        pt.themeModeLight,
        pt.themeModeDark,
      ],
      ['Tema', 'Sistema', 'Claro', 'Escuro'],
    );
  });
}
