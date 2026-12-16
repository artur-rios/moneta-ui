// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_product_view_i_read_only_list_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppProductViewIReadOnlyListDataOutput$Request
_$AppProductViewIReadOnlyListDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return AppProductViewIReadOnlyListDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppProductViewIReadOnlyListDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: (json['data'] as List<dynamic>?)
        ?.map((e) => AppProductView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$AppProductViewIReadOnlyListDataOutput$RequestToJson(
  AppProductViewIReadOnlyListDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppProductViewIReadOnlyListDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
