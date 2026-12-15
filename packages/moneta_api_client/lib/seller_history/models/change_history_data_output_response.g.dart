// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_history_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeHistoryDataOutput$Response _$ChangeHistoryDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return ChangeHistoryDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: ChangeHistoryDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : ChangeHistory.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$ChangeHistoryDataOutput$ResponseToJson(
  ChangeHistoryDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?ChangeHistoryDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
