// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'due_report_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DueReportDataOutput$Request _$DueReportDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return DueReportDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: DueReportDataOutput$Request._read_timestamp(json['timestamp']),
    data: json['data'] == null
        ? null
        : DueReport.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$DueReportDataOutput$RequestToJson(
  DueReportDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?DueReportDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
