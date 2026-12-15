// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charged_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargedReport _$ChargedReportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['from', 'to', 'by', 'currencies'],
    disallowNullValues: const ['from', 'to', 'by'],
  );
  return ChargedReport(
    from: json['from'] as String?,
    to: json['to'] as String?,
    by: ChargedReport._read_by(json['by']),
    currencies: (json['currencies'] as List<dynamic>?)
        ?.map((e) => ChargedCurrency.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$ChargedReportToJson(ChargedReport instance) =>
    <String, dynamic>{
      'from': ?instance.from,
      'to': ?instance.to,
      'by': ?ChargedReport._write_by(instance.by),
      'currencies': ?instance.currencies?.map((e) => e.toJson()).toList(),
    };
