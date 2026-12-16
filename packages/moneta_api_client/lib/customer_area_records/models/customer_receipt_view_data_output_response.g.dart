// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_receipt_view_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerReceiptViewDataOutput$Response
_$CustomerReceiptViewDataOutput$ResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return CustomerReceiptViewDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: CustomerReceiptViewDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : CustomerReceiptView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$CustomerReceiptViewDataOutput$ResponseToJson(
  CustomerReceiptViewDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?CustomerReceiptViewDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
