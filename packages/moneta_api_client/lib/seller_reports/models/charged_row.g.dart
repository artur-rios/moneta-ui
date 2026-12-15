// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charged_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargedRow _$ChargedRowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['period', 'charged', 'refunded', 'kept'],
    disallowNullValues: const ['period', 'charged', 'refunded', 'kept'],
  );
  return ChargedRow(
    period: json['period'] as String?,
    charged: ChargedRow._read_charged(json['charged']),
    refunded: ChargedRow._read_refunded(json['refunded']),
    kept: ChargedRow._read_kept(json['kept']),
  );
}

Map<String, dynamic> _$ChargedRowToJson(ChargedRow instance) =>
    <String, dynamic>{
      'period': ?instance.period,
      'charged': ?ChargedRow._write_charged(instance.charged),
      'refunded': ?ChargedRow._write_refunded(instance.refunded),
      'kept': ?ChargedRow._write_kept(instance.kept),
    };
