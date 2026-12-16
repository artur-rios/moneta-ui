// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_endpoint_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebhookEndpointView _$WebhookEndpointViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['url', 'secretSetAt'],
    disallowNullValues: const ['secretSetAt'],
  );
  return WebhookEndpointView(
    url: json['url'] as String?,
    secretSetAt: WebhookEndpointView._read_secretSetAt(json['secretSetAt']),
  );
}

Map<String, dynamic> _$WebhookEndpointViewToJson(
  WebhookEndpointView instance,
) => <String, dynamic>{
  'url': ?instance.url,
  'secretSetAt': ?WebhookEndpointView._write_secretSetAt(instance.secretSetAt),
};
