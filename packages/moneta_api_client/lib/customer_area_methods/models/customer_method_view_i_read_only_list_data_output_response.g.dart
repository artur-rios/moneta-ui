// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_method_view_i_read_only_list_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerMethodViewIReadOnlyListDataOutput$Response
_$CustomerMethodViewIReadOnlyListDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return CustomerMethodViewIReadOnlyListDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp:
        CustomerMethodViewIReadOnlyListDataOutput$Response._read_timestamp(
          json['timestamp'],
        ),
    success: json['success'] as bool?,
    data: (json['data'] as List<dynamic>?)
        ?.map((e) => CustomerMethodView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$CustomerMethodViewIReadOnlyListDataOutput$ResponseToJson(
  CustomerMethodViewIReadOnlyListDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?CustomerMethodViewIReadOnlyListDataOutput$Response._write_timestamp(
        instance.timestamp,
      ),
  'success': ?instance.success,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
