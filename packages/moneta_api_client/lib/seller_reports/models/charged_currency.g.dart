// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charged_currency.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargedCurrency _$ChargedCurrencyFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['currency', 'charged', 'refunded', 'kept', 'rows'],
    disallowNullValues: const ['charged', 'refunded', 'kept'],
  );
  return ChargedCurrency(
    currency: json['currency'] as String?,
    charged: ChargedCurrency._read_charged(json['charged']),
    refunded: ChargedCurrency._read_refunded(json['refunded']),
    kept: ChargedCurrency._read_kept(json['kept']),
    rows: (json['rows'] as List<dynamic>?)
        ?.map((e) => ChargedRow.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$ChargedCurrencyToJson(ChargedCurrency instance) =>
    <String, dynamic>{
      'currency': ?instance.currency,
      'charged': ?ChargedCurrency._write_charged(instance.charged),
      'refunded': ?ChargedCurrency._write_refunded(instance.refunded),
      'kept': ?ChargedCurrency._write_kept(instance.kept),
      'rows': ?instance.rows?.map((e) => e.toJson()).toList(),
    };
