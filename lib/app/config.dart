import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The build's public settings, read from `--dart-define` (Operations & Infrastructure Document §3). Everything here
/// is compiled into the page and readable by anyone: never a secret. The payment companies' public keys are not
/// build settings; they reach the checkout from the API.
class AppConfig {
  const AppConfig({required this.apiUrl});

  /// `MONETA_API_URL`: the API's root, `http://localhost:8080` when not given.
  factory AppConfig.fromEnvironment() => const AppConfig(
    apiUrl: String.fromEnvironment(
      'MONETA_API_URL',
      defaultValue: 'http://localhost:8080',
    ),
  );

  final String apiUrl;
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
