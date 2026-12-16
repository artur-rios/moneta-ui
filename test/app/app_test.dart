import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/app.dart';
import 'package:moneta_ui/app/router.dart';

Future<void> _pump(
  WidgetTester tester,
  Locale locale, {
  String at = '/',
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [initialLocationProvider.overrideWithValue(at)],
      child: const MonetaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given a Brazilian browser, when the app opens, then it speaks Portuguese',
    (tester) async {
      await _pump(tester, const Locale('pt', 'BR'), at: '/nowhere');

      expect(find.text('Página não encontrada'), findsOneWidget);
    },
  );

  testWidgets(
    'given an English browser, when the app opens, then it speaks English',
    (tester) async {
      await _pump(tester, const Locale('en', 'US'), at: '/nowhere');

      expect(find.text('Page not found'), findsOneWidget);
    },
  );

  testWidgets(
    'given any other language, when the app opens, then it falls back to English',
    (tester) async {
      await _pump(tester, const Locale('de', 'DE'), at: '/nowhere');

      expect(find.text('Page not found'), findsOneWidget);
    },
  );

  testWidgets(
    'given an address no page has, when opened, then it says the page was not found',
    (tester) async {
      await _pump(tester, const Locale('en', 'US'), at: '/nowhere');

      expect(find.text('Page not found'), findsOneWidget);
    },
  );
}
