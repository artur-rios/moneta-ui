import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session.dart';

/// Where the session is kept; replaced in tests.
final sessionStoreProvider = Provider<SessionStore>(
  (ref) => const SecureSessionStore(),
);

/// The session read back before the first frame (`main`), so the first route already knows who is signed in.
final initialSessionProvider = Provider<Session?>((ref) => null);

/// The clock sessions expire by; replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The signed-in session, or null.
final sessionProvider = NotifierProvider<SessionController, Session?>(
  SessionController.new,
);

class SessionController extends Notifier<Session?> {
  @override
  Session? build() {
    final restored = ref.read(initialSessionProvider);
    return restored == null || restored.isExpiredAt(_now()) ? null : restored;
  }

  DateTime _now() => ref.read(clockProvider)();

  /// Starts [session] and keeps it for the next visit.
  Future<void> grant(Session session) async {
    state = session;
    await ref.read(sessionStoreProvider).write(session);
  }

  /// Ends the session: Heimdall has no sign-out, so forgetting the token is signing out.
  Future<void> signOut() async {
    state = null;
    await ref.read(sessionStoreProvider).clear();
  }

  /// The token to send, or null when there is none; an expired session ends here.
  String? currentToken() {
    final session = state;
    if (session == null) {
      return null;
    }
    if (session.isExpiredAt(_now())) {
      unawaited(signOut());
      return null;
    }
    return session.token;
  }
}
