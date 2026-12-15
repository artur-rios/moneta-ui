// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_customer_view_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCustomerViewDataOutput$Response _$AppCustomerViewDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return AppCustomerViewDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppCustomerViewDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : AppCustomerView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppCustomerViewDataOutput$ResponseToJson(
  AppCustomerViewDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppCustomerViewDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
