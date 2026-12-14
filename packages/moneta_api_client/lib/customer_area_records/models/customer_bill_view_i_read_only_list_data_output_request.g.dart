// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_bill_view_i_read_only_list_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerBillViewIReadOnlyListDataOutput$Request
_$CustomerBillViewIReadOnlyListDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return CustomerBillViewIReadOnlyListDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: CustomerBillViewIReadOnlyListDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: (json['data'] as List<dynamic>?)
        ?.map((e) => CustomerBillView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$CustomerBillViewIReadOnlyListDataOutput$RequestToJson(
  CustomerBillViewIReadOnlyListDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?CustomerBillViewIReadOnlyListDataOutput$Request._write_timestamp(
        instance.timestamp,
      ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
