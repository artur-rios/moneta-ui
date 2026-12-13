import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/integrations.dart';

final integrationsRepositoryProvider = Provider<IntegrationsRepository>(
  (ref) => ApiIntegrationsRepository(ref.watch(apiProvider)),
);

/// [IntegrationsRepository] over the generated client.
class ApiIntegrationsRepository implements IntegrationsRepository {
  ApiIntegrationsRepository(this._api);

  final api.Api _api;

  @override
  Future<List<Integration>> integrations(String sellerId) async {
    final data = (await _api.integrations.integrationsList(sellerId: sellerId))
        .data;
    return [
      for (final integration in data?.integrations ?? <api.IntegrationView>[])
        Integration(
          id: integration.id ?? '',
          name: integration.name ?? '',
          keys: [
            for (final key in integration.keys ?? <api.ApiKeyView>[])
              ApiKey(
                id: key.id ?? '',
                prefix: key.prefix ?? '',
                createdAt:
                    key.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
                lastUsedAt: key.lastUsedAt,
              ),
          ],
        ),
    ];
  }

  @override
  Future<IntegrationResult> create(String sellerId, String name) => _answer(
    () => _api.integrations.integrationsCreate(
      sellerId: sellerId,
      body: api.CreateIntegrationCommand(name: name),
    ),
  );

  @override
  Future<IntegrationResult> delete(String sellerId, String integrationId) =>
      _answer(
        () => _api.integrations.integrationsDelete(
          sellerId: sellerId,
          integrationId: integrationId,
        ),
      );

  @override
  Future<IntegrationResult> createKey(String sellerId, String integrationId) =>
      _answer(() async {
        final created = await _api.integrations.integrationsCreateKey(
          sellerId: sellerId,
          integrationId: integrationId,
        );
        return created.data?.secret;
      });

  @override
  Future<IntegrationResult> revokeKey(
    String sellerId,
    String integrationId,
    String keyId,
  ) => _answer(
    () => _api.integrations.integrationsRevokeKey(
      sellerId: sellerId,
      integrationId: integrationId,
      keyId: keyId,
    ),
  );

  /// Runs [call]; a [String] it answers is a new key's secret.
  Future<IntegrationResult> _answer(Future<Object?> Function() call) async {
    try {
      final answer = await call();
      return IntegrationSaved(secret: answer is String ? answer : null);
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty
          ? const IntegrationUnavailable()
          : IntegrationRefused(failure.errors.join('\n'));
    }
  }
}
