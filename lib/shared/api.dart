import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart';

import '../app/config.dart';

/// The HTTP client every feature's data layer reaches the API through.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ref.watch(appConfigProvider).apiUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      followRedirects: false,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// The generated client (packages/moneta_api_client) over [dioProvider].
final apiProvider = Provider<Api>((ref) => Api(ref.watch(dioProvider)));
