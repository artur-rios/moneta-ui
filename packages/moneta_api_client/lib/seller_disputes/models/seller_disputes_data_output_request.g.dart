// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_disputes_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerDisputesDataOutput$Request _$SellerDisputesDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return SellerDisputesDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: SellerDisputesDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : SellerDisputes.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$SellerDisputesDataOutput$RequestToJson(
  SellerDisputesDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?SellerDisputesDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
