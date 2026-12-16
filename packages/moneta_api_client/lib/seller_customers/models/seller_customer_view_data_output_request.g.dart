// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_customer_view_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerCustomerViewDataOutput$Request
_$SellerCustomerViewDataOutput$RequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return SellerCustomerViewDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: SellerCustomerViewDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : SellerCustomerView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$SellerCustomerViewDataOutput$RequestToJson(
  SellerCustomerViewDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?SellerCustomerViewDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
