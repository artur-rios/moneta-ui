// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_bill_view_i_read_only_list_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerBillViewIReadOnlyListDataOutput$Response
_$CustomerBillViewIReadOnlyListDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return CustomerBillViewIReadOnlyListDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: CustomerBillViewIReadOnlyListDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: (json['data'] as List<dynamic>?)
        ?.map((e) => CustomerBillView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$CustomerBillViewIReadOnlyListDataOutput$ResponseToJson(
  CustomerBillViewIReadOnlyListDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?CustomerBillViewIReadOnlyListDataOutput$Response._write_timestamp(
        instance.timestamp,
      ),
  'success': ?instance.success,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
