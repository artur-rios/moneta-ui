// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'due_currency.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DueCurrency _$DueCurrencyFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['currency', 'openBills', 'renewals', 'total'],
    disallowNullValues: const ['openBills', 'renewals', 'total'],
  );
  return DueCurrency(
    currency: json['currency'] as String?,
    openBills: DueCurrency._read_openBills(json['openBills']),
    renewals: DueCurrency._read_renewals(json['renewals']),
    total: DueCurrency._read_total(json['total']),
  );
}

Map<String, dynamic> _$DueCurrencyToJson(DueCurrency instance) =>
    <String, dynamic>{
      'currency': ?instance.currency,
      'openBills': ?DueCurrency._write_openBills(instance.openBills),
      'renewals': ?DueCurrency._write_renewals(instance.renewals),
      'total': ?DueCurrency._write_total(instance.total),
    };
