// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_disputes_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerDisputesDataOutput$Response _$SellerDisputesDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return SellerDisputesDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: SellerDisputesDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : SellerDisputes.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$SellerDisputesDataOutput$ResponseToJson(
  SellerDisputesDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?SellerDisputesDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
