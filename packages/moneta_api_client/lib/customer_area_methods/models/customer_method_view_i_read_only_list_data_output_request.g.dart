// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_method_view_i_read_only_list_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerMethodViewIReadOnlyListDataOutput$Request
_$CustomerMethodViewIReadOnlyListDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return CustomerMethodViewIReadOnlyListDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp:
        CustomerMethodViewIReadOnlyListDataOutput$Request._read_timestamp(
          json['timestamp'],
        ),
    data: (json['data'] as List<dynamic>?)
        ?.map((e) => CustomerMethodView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$CustomerMethodViewIReadOnlyListDataOutput$RequestToJson(
  CustomerMethodViewIReadOnlyListDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?CustomerMethodViewIReadOnlyListDataOutput$Request._write_timestamp(
        instance.timestamp,
      ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
