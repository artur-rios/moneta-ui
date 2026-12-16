import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:moneta_ui/shared/api.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/session/customer_session.dart';
import 'package:moneta_ui/shared/session/customer_session_controller.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/session/session_controller.dart';

/// An answer the fake API gives: a status and a JSON body.
class FakeResponse {
  const FakeResponse(this.status, [this.body = const <String, Object?>{}]);

  final int status;
  final Object? body;
}

/// A request the fake API received.
class FakeRequest {
  const FakeRequest(
    this.method,
    this.path,
    this.headers,
    this.body, {
    this.query = const <String, String>{},
  });

  final String method;
  final String path;
  final Map<String, Object?> headers;
  final Object? body;

  /// The query string's parameters.
  final Map<String, String> query;
}

/// Dio's transport, answered from [routes] by `METHOD /path` (the query string left out). An unmatched request is a
/// test failure, not a silent 404.
class FakeApi implements HttpClientAdapter {
  final routes = <String, FakeResponse Function(FakeRequest request)>{};
  final requests = <FakeRequest>[];

  void on(String route, FakeResponse response) =>
      routes[route] = (_) => response;

  /// Answers [route] by calling [answer] for each request.
  void route(String route, FakeResponse Function(FakeRequest request) answer) =>
      routes[route] = answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Object? body;
    if (requestStream != null) {
      final bytes = await requestStream.expand((chunk) => chunk).toList();
      body = bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes));
    } else if (options.data != null) {
      body = options.data is String
          ? jsonDecode(options.data as String)
          : options.data;
    }
    final request = FakeRequest(
      options.method,
      options.uri.path,
      Map<String, Object?>.from(options.headers),
      body,
      query: options.uri.queryParameters,
    );
    requests.add(request);
    final route = routes['${options.method} ${options.uri.path}'];
    if (route == null) {
      throw StateError('No fake answer for ${options.method} ${options.uri}');
    }
    final answer = route(request);
    return ResponseBody.fromString(
      jsonEncode(answer.body),
      answer.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A session store kept in memory.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.session]);

  Session? session;

  @override
  Future<Session?> read() async => session;

  @override
  Future<void> write(Session session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}

/// A customer session kept in memory.
class MemoryCustomerSessionStore implements CustomerSessionStore {
  MemoryCustomerSessionStore([this.session]);

  CustomerSession? session;

  @override
  Future<CustomerSession?> read() async => session;

  @override
  Future<void> write(CustomerSession session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}

CustomerSession testCustomerSession({
  String? returnUrl = 'https://app.example.com/account',
}) => CustomerSession(
  token: 'customer-token-1',
  customerId: 'c0ffee00-0000-4000-8000-000000000001',
  customerName: 'Ada',
  customerEmail: 'ada@example.com',
  sellerId: 'c0ffee00-0000-4000-8000-000000000002',
  sellerName: 'Shop',
  returnUrl: returnUrl,
);

/// The instant tests run at.
final testNow = DateTime.utc(2026, 12, 13, 12);

Session testSession({SessionRole role = SessionRole.platformAdmin}) => Session(
  token: 'token-1',
  expiresAt: testNow.add(const Duration(hours: 1)),
  role: role,
);

/// The overrides that put [api] behind the app's client, [store] behind its session, and [testNow] on its clock.
List<Override> fakeApiOverrides(
  FakeApi api, {
  MemorySessionStore? store,
  Session? session,
  MemoryPreferences? preferences,
  MemoryCustomerSessionStore? customerStore,
}) => [
  dioProvider.overrideWith((ref) {
    final dio = buildDio(ref)..httpClientAdapter = api;
    ref.onDispose(dio.close);
    return dio;
  }),
  sessionStoreProvider.overrideWithValue(store ?? MemorySessionStore(session)),
  initialSessionProvider.overrideWithValue(session),
  clockProvider.overrideWithValue(() => testNow),
  preferencesProvider.overrideWithValue(preferences ?? MemoryPreferences()),
  customerSessionStoreProvider.overrideWithValue(
    customerStore ?? MemoryCustomerSessionStore(),
  ),
  initialCustomerSessionProvider.overrideWithValue(customerStore?.session),
];

Map<String, Object?> envelope(
  Object? data, {
  List<String> errors = const [],
  List<String> messages = const [],
}) => <String, Object?>{
  'data': data,
  'messages': messages,
  'errors': errors,
  'success': errors.isEmpty,
  'timestamp': testNow.toIso8601String(),
};

/// A seller in `GET /api/me/sellers`' list.
Map<String, Object?> membership(
  String id,
  String name, {
  String role = 'Owner',
  String state = 'Active',
  String country = 'BR',
}) => {
  'sellerId': id,
  'name': name,
  'country': country,
  'state': state,
  'role': role,
};
