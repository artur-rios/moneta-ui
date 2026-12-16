// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_customer_records_view_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCustomerRecordsViewDataOutput$Response
_$AppCustomerRecordsViewDataOutput$ResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return AppCustomerRecordsViewDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppCustomerRecordsViewDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : AppCustomerRecordsView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppCustomerRecordsViewDataOutput$ResponseToJson(
  AppCustomerRecordsViewDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppCustomerRecordsViewDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
