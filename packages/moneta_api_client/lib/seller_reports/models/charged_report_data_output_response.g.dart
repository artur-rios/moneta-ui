// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charged_report_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargedReportDataOutput$Response _$ChargedReportDataOutput$ResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return ChargedReportDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: ChargedReportDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : ChargedReport.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$ChargedReportDataOutput$ResponseToJson(
  ChargedReportDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?ChargedReportDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
