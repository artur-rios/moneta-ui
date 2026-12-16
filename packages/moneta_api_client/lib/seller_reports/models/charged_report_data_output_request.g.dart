// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charged_report_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargedReportDataOutput$Request _$ChargedReportDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return ChargedReportDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: ChargedReportDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : ChargedReport.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$ChargedReportDataOutput$RequestToJson(
  ChargedReportDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?ChargedReportDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
