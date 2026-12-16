import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/session/session_controller.dart';

import '../../support/fake_api.dart';

ProviderContainer _container({
  Session? restored,
  MemorySessionStore? store,
  DateTime? now,
}) {
  final container = ProviderContainer(
    overrides: [
      sessionStoreProvider.overrideWithValue(store ?? MemorySessionStore()),
      initialSessionProvider.overrideWithValue(restored),
      clockProvider.overrideWithValue(() => now ?? testNow),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test(
    'given a session, when it is written and read back, then nothing is lost',
    () {
      final session = testSession();

      final copy = Session.fromJson(session.toJson());

      expect(copy.token, session.token);
      expect(copy.expiresAt, session.expiresAt);
      expect(copy.role, SessionRole.platformAdmin);
    },
  );

  test('given a session restored at startup, when it has not expired, then it is the signed-in session', () {
    final container = _container(restored: testSession());

    expect(container.read(sessionProvider)?.token, 'token-1');
  });

  test('given a session restored at startup, when it has expired, then nobody is signed in', () {
    final container = _container(
      restored: testSession(),
      now: testNow.add(const Duration(hours: 1)),
    );

    expect(container.read(sessionProvider), isNull);
  });

  test('given a granted session, when it is granted, then it is kept for the next visit', () async {
    final store = MemorySessionStore();
    final container = _container(store: store);

    await container.read(sessionProvider.notifier).grant(testSession());

    expect(container.read(sessionProvider)?.token, 'token-1');
    expect(store.session?.token, 'token-1');
  });

  test('given a signed-in session, when signing out, then the session and its stored copy are gone', () async {
    final store = MemorySessionStore(testSession());
    final container = _container(restored: testSession(), store: store);

    await container.read(sessionProvider.notifier).signOut();

    expect(container.read(sessionProvider), isNull);
    expect(store.session, isNull);
  });

  test('given a session that expired while open, when its token is asked for, then none is given and it ends', () async {
    final store = MemorySessionStore(testSession());
    var now = testNow;
    final container = ProviderContainer(
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        initialSessionProvider.overrideWithValue(testSession()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    container.read(sessionProvider);
    now = testNow.add(const Duration(hours: 2));

    final token = container.read(sessionProvider.notifier).currentToken();
    await Future<void>.delayed(Duration.zero);

    expect(token, isNull);
    expect(container.read(sessionProvider), isNull);
    expect(store.session, isNull);
  });

  test('given an expired stored session, when it is restored, then it is cleared and none is returned', () async {
    final store = MemorySessionStore(testSession());

    final restored = await restoreSession(
      store,
      testNow.add(const Duration(hours: 2)),
    );

    expect(restored, isNull);
    expect(store.session, isNull);
  });

  test('given a live stored session, when it is restored, then it is kept and returned', () async {
    final session = testSession();
    final store = MemorySessionStore(session);

    final restored = await restoreSession(store, testNow);

    expect(restored, same(session));
    expect(store.session, same(session));
  });

  test(
    'given no stored session, when it is restored, then none is returned',
    () async {
      expect(await restoreSession(MemorySessionStore(), testNow), isNull);
    },
  );
}
