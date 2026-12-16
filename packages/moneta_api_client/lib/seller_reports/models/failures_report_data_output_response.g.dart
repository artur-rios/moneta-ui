// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'failures_report_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FailuresReportDataOutput$Response _$FailuresReportDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return FailuresReportDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: FailuresReportDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : FailuresReport.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$FailuresReportDataOutput$ResponseToJson(
  FailuresReportDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?FailuresReportDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
