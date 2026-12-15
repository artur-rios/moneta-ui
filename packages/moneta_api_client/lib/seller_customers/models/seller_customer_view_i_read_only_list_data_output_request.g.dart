// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_customer_view_i_read_only_list_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerCustomerViewIReadOnlyListDataOutput$Request
_$SellerCustomerViewIReadOnlyListDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return SellerCustomerViewIReadOnlyListDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp:
        SellerCustomerViewIReadOnlyListDataOutput$Request._read_timestamp(
          json['timestamp'],
        ),
    data: (json['data'] as List<dynamic>?)
        ?.map((e) => SellerCustomerView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$SellerCustomerViewIReadOnlyListDataOutput$RequestToJson(
  SellerCustomerViewIReadOnlyListDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?SellerCustomerViewIReadOnlyListDataOutput$Request._write_timestamp(
        instance.timestamp,
      ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
