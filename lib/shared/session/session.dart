import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Who is signed in: the platform admin sees the platform pages, a member the seller area (FR-AU-01, FR-AU-03).
enum SessionRole { member, platformAdmin }

/// A signed-in session: Heimdall's access token, which lasts an hour and cannot be refreshed. When it expires, or the
/// API refuses it, the session ends and the person signs in again.
class Session {
  const Session({
    required this.token,
    required this.expiresAt,
    required this.role,
  });

  factory Session.fromJson(Map<String, Object?> json) => Session(
    token: json['token']! as String,
    expiresAt: DateTime.parse(json['expiresAt']! as String),
    role: SessionRole.values.byName(json['role']! as String),
  );

  final String token;
  final DateTime expiresAt;
  final SessionRole role;

  bool get isPlatformAdmin => role == SessionRole.platformAdmin;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  Map<String, Object?> toJson() => <String, Object?>{
    'token': token,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'role': role.name,
  };
}

/// Where the session is kept between visits.
abstract interface class SessionStore {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();
}

/// The session [store] keeps, or null; an expired one is forgotten here, at startup, so the browser no longer holds
/// it: the public home page (`/`, IR-28) takes a browser that holds a session to the app, and an expired one would
/// otherwise keep sending its visitor away from it.
Future<Session?> restoreSession(SessionStore store, DateTime now) async {
  final session = await store.read();
  if (session != null && session.isExpiredAt(now)) {
    await store.clear();
    return null;
  }
  return session;
}

/// The session in flutter_secure_storage, as heimdall-ui keeps its own (Technology Stack Document).
class SecureSessionStore implements SessionStore {
  const SecureSessionStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'moneta.session';

  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      return raw == null
          ? null
          : Session.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      // Unreadable, or written by another version: as good as none.
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(Session session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
