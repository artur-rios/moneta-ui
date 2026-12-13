/// An app of the seller's (UC-13), with its active API keys.
class Integration {
  const Integration({required this.id, required this.name, required this.keys});

  final String id;
  final String name;
  final List<ApiKey> keys;
}

/// An API key as listed: its prefix and times, never the key itself (FR-IN-06).
class ApiKey {
  const ApiKey({
    required this.id,
    required this.prefix,
    required this.createdAt,
    this.lastUsedAt,
  });

  final String id;
  final String prefix;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
}

/// What a change to an integration or a key came to.
sealed class IntegrationResult {
  const IntegrationResult();
}

/// Done; [secret] holds a new key, in the one answer that shows it (FR-IN-02).
final class IntegrationSaved extends IntegrationResult {
  const IntegrationSaved({this.secret});

  final String? secret;
}

/// The API refused, saying why.
final class IntegrationRefused extends IntegrationResult {
  const IntegrationRefused(this.message);

  final String message;
}

/// The API could not be reached.
final class IntegrationUnavailable extends IntegrationResult {
  const IntegrationUnavailable();
}

abstract interface class IntegrationsRepository {
  Future<List<Integration>> integrations(String sellerId);

  Future<IntegrationResult> create(String sellerId, String name);

  Future<IntegrationResult> delete(String sellerId, String integrationId);

  Future<IntegrationResult> createKey(String sellerId, String integrationId);

  Future<IntegrationResult> revokeKey(
    String sellerId,
    String integrationId,
    String keyId,
  );
}
