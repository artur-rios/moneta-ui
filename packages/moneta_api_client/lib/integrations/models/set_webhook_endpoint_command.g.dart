// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_webhook_endpoint_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetWebhookEndpointCommand _$SetWebhookEndpointCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['url']);
  return SetWebhookEndpointCommand(url: json['url'] as String?);
}

Map<String, dynamic> _$SetWebhookEndpointCommandToJson(
  SetWebhookEndpointCommand instance,
) => <String, dynamic>{'url': ?instance.url};
