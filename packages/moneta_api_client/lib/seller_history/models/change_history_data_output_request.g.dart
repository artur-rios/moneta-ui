// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_history_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeHistoryDataOutput$Request _$ChangeHistoryDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return ChangeHistoryDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: ChangeHistoryDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : ChangeHistory.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$ChangeHistoryDataOutput$RequestToJson(
  ChangeHistoryDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?ChangeHistoryDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
