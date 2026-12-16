// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_endpoint_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebhookEndpointCommandOutput _$WebhookEndpointCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['endpoint', 'secret']);
  return WebhookEndpointCommandOutput(
    endpoint: json['endpoint'] == null
        ? null
        : WebhookEndpointView.fromJson(
            json['endpoint'] as Map<String, dynamic>,
          ),
    secret: json['secret'] as String?,
  );
}

Map<String, dynamic> _$WebhookEndpointCommandOutputToJson(
  WebhookEndpointCommandOutput instance,
) => <String, dynamic>{
  'endpoint': ?instance.endpoint?.toJson(),
  'secret': ?instance.secret,
};
