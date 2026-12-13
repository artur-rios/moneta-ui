import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/config.dart';
import 'package:moneta_ui/shared/api.dart';

void main() {
  test('given the configured address, when the client is built, then it calls that address', () {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(apiUrl: 'https://api.example'),
        ),
      ],
    );
    addTearDown(container.dispose);

    final Dio dio = container.read(dioProvider);

    expect(dio.options.baseUrl, 'https://api.example');
    expect(dio.options.followRedirects, isFalse);
  });

  test('given no build setting, when the config is read, then the local API is used', () {
    expect(AppConfig.fromEnvironment().apiUrl, 'http://localhost:8080');
  });
}
