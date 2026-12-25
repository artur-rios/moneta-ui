import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/app.dart';
import 'package:moneta_ui/app/router.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/session/session.dart';

import 'fake_api.dart';

/// The whole app at [at], in English, over [api], in a window of [size]; returns its provider container.
Future<ProviderContainer> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  String at = '/',
  Session? session,
  MemorySessionStore? store,
  Locale locale = const Locale('en', 'US'),
  MemoryPreferences? preferences,
  MemoryCustomerSessionStore? customerStore,
  List<Override> overrides = const [],
  Size size = const Size(1280, 1600),
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      initialLocationProvider.overrideWithValue(at),
      ...fakeApiOverrides(
        api,
        store: store ?? MemorySessionStore(session),
        session: session,
        preferences: preferences,
        customerStore: customerStore,
      ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MonetaApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
