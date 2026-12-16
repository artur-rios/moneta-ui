// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_checkout_view_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCheckoutViewDataOutput$Response _$AppCheckoutViewDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return AppCheckoutViewDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppCheckoutViewDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : AppCheckoutView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppCheckoutViewDataOutput$ResponseToJson(
  AppCheckoutViewDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppCheckoutViewDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
