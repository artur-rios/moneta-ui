// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_checkout_view_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCheckoutViewDataOutput$Request _$AppCheckoutViewDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return AppCheckoutViewDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppCheckoutViewDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : AppCheckoutView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppCheckoutViewDataOutput$RequestToJson(
  AppCheckoutViewDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppCheckoutViewDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
