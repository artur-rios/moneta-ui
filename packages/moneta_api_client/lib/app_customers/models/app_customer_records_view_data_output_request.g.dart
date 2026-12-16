// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_customer_records_view_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCustomerRecordsViewDataOutput$Request
_$AppCustomerRecordsViewDataOutput$RequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return AppCustomerRecordsViewDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppCustomerRecordsViewDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : AppCustomerRecordsView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppCustomerRecordsViewDataOutput$RequestToJson(
  AppCustomerRecordsViewDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppCustomerRecordsViewDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
