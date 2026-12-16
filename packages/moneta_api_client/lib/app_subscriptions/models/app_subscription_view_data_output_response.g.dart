// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_subscription_view_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSubscriptionViewDataOutput$Response
_$AppSubscriptionViewDataOutput$ResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return AppSubscriptionViewDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppSubscriptionViewDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : AppSubscriptionView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppSubscriptionViewDataOutput$ResponseToJson(
  AppSubscriptionViewDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppSubscriptionViewDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
