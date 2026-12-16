// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_delivery_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebhookDeliveryView _$WebhookDeliveryViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'eventId',
      'eventType',
      'state',
      'attempts',
      'createdAt',
      'lastAttemptAt',
      'lastStatusCode',
      'lastDurationMs',
      'nextAttemptAt',
    ],
    disallowNullValues: const ['id', 'eventId', 'attempts', 'createdAt'],
  );
  return WebhookDeliveryView(
    id: json['id'] as String?,
    eventId: json['eventId'] as String?,
    eventType: json['eventType'] as String?,
    state: json['state'] as String?,
    attempts: WebhookDeliveryView._read_attempts(json['attempts']),
    createdAt: WebhookDeliveryView._read_createdAt(json['createdAt']),
    lastAttemptAt: WebhookDeliveryView._read_lastAttemptAt(
      json['lastAttemptAt'],
    ),
    lastStatusCode: WebhookDeliveryView._read_lastStatusCode(
      json['lastStatusCode'],
    ),
    lastDurationMs: WebhookDeliveryView._read_lastDurationMs(
      json['lastDurationMs'],
    ),
    nextAttemptAt: WebhookDeliveryView._read_nextAttemptAt(
      json['nextAttemptAt'],
    ),
  );
}

Map<String, dynamic> _$WebhookDeliveryViewToJson(
  WebhookDeliveryView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'eventId': ?instance.eventId,
  'eventType': ?instance.eventType,
  'state': ?instance.state,
  'attempts': ?WebhookDeliveryView._write_attempts(instance.attempts),
  'createdAt': ?WebhookDeliveryView._write_createdAt(instance.createdAt),
  'lastAttemptAt': ?WebhookDeliveryView._write_lastAttemptAt(
    instance.lastAttemptAt,
  ),
  'lastStatusCode': ?WebhookDeliveryView._write_lastStatusCode(
    instance.lastStatusCode,
  ),
  'lastDurationMs': ?WebhookDeliveryView._write_lastDurationMs(
    instance.lastDurationMs,
  ),
  'nextAttemptAt': ?WebhookDeliveryView._write_nextAttemptAt(
    instance.nextAttemptAt,
  ),
};
