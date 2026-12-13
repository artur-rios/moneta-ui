import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart';

import '../app/config.dart';
import '../app/session/session_controller.dart';

/// The HTTP client every feature's data layer reaches the API through. It sends the session's token, and ends the
/// session when the API refuses it (UC-01 AF-01: the UI returns to sign-in).
final dioProvider = Provider<Dio>((ref) {
  final dio = buildDio(ref);
  ref.onDispose(dio.close);
  return dio;
});

/// [dioProvider]'s client, which tests build over a fake transport.
Dio buildDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ref.watch(appConfigProvider).apiUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      followRedirects: false,
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(sessionProvider.notifier).currentToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401 &&
            error.requestOptions.headers.containsKey('Authorization')) {
          unawaited(ref.read(sessionProvider.notifier).signOut());
        }
        handler.next(error);
      },
    ),
  );
  return dio;
}

/// The generated client (packages/moneta_api_client) over [dioProvider].
final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));

/// Why an API call failed: its HTTP status (0 when no answer came) and the envelope's errors.
class ApiFailure implements Exception {
  const ApiFailure(this.status, [this.errors = const <String>[]]);

  factory ApiFailure.from(Object error) {
    if (error is DioException && error.response != null) {
      final data = error.response!.data;
      final errors =
          data is Map<String, Object?> && data['errors'] is List<Object?>
          ? <String>[
              for (final item in data['errors']! as List<Object?>)
                if (item is String) item,
            ]
          : const <String>[];
      return ApiFailure(error.response!.statusCode ?? 0, errors);
    }
    return const ApiFailure(0);
  }

  final int status;
  final List<String> errors;

  bool has(String error) => errors.contains(error);

  @override
  String toString() => 'ApiFailure($status, $errors)';
}
