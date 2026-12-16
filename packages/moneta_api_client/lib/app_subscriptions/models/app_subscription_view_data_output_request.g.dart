// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_subscription_view_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSubscriptionViewDataOutput$Request
_$AppSubscriptionViewDataOutput$RequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return AppSubscriptionViewDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppSubscriptionViewDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : AppSubscriptionView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppSubscriptionViewDataOutput$RequestToJson(
  AppSubscriptionViewDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppSubscriptionViewDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
