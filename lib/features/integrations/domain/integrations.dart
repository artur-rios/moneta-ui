/// An app of the seller's (UC-13), with its active API keys and, if set, its webhook endpoint (UC-14).
class Integration {
  const Integration({
    required this.id,
    required this.name,
    required this.keys,
    this.webhookUrl,
  });

  final String id;
  final String name;
  final List<ApiKey> keys;

  /// Where it receives events; null when nothing is delivered to it.
  final String? webhookUrl;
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

/// One event on its way to an integration (UC-15, FR-EV-10).
class Delivery {
  const Delivery({
    required this.id,
    required this.eventId,
    required this.eventType,
    required this.state,
    required this.attempts,
    required this.createdAt,
    this.lastAttemptAt,
    this.lastStatusCode,
    this.nextAttemptAt,
  });

  final String id;
  final String eventId;
  final String eventType;

  /// Pending, Delivered or GivenUp.
  final String state;
  final int attempts;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;

  /// The last answer's status; null when the endpoint did not answer.
  final int? lastStatusCode;

  /// When it is tried again, while Pending.
  final DateTime? nextAttemptAt;
}

/// What a change to an integration or a key came to.
sealed class IntegrationResult {
  const IntegrationResult();
}

/// Done; [secret] holds a new key or signing secret, in the one answer that shows it (FR-IN-02, FR-EV-02).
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

  Future<IntegrationResult> setEndpoint(
    String sellerId,
    String integrationId,
    String url,
  );

  Future<IntegrationResult> replaceSecret(
    String sellerId,
    String integrationId,
  );

  Future<IntegrationResult> removeEndpoint(
    String sellerId,
    String integrationId,
  );

  Future<List<Delivery>> deliveries(String sellerId, String integrationId);

  Future<IntegrationResult> resend(
    String sellerId,
    String integrationId,
    String eventId,
  );
}
