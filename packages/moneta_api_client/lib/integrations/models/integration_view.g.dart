// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'integration_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntegrationView _$IntegrationViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'name', 'deletedAt', 'keys', 'webhookEndpoint'],
    disallowNullValues: const ['id'],
  );
  return IntegrationView(
    id: json['id'] as String?,
    name: json['name'] as String?,
    deletedAt: IntegrationView._read_deletedAt(json['deletedAt']),
    keys: (json['keys'] as List<dynamic>?)
        ?.map((e) => ApiKeyView.fromJson(e as Map<String, dynamic>))
        .toList(),
    webhookEndpoint: json['webhookEndpoint'] == null
        ? null
        : WebhookEndpointView.fromJson(
            json['webhookEndpoint'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$IntegrationViewToJson(IntegrationView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'name': ?instance.name,
      'deletedAt': ?IntegrationView._write_deletedAt(instance.deletedAt),
      'keys': ?instance.keys?.map((e) => e.toJson()).toList(),
      'webhookEndpoint': ?instance.webhookEndpoint?.toJson(),
    };
