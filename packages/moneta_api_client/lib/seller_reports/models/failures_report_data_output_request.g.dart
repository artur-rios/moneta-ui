// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'failures_report_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FailuresReportDataOutput$Request _$FailuresReportDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return FailuresReportDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: FailuresReportDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : FailuresReport.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$FailuresReportDataOutput$RequestToJson(
  FailuresReportDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?FailuresReportDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
