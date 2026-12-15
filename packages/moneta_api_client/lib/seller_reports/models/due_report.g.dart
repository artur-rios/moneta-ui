// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'due_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DueReport _$DueReportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['from', 'to', 'currencies', 'bills', 'renewals'],
    disallowNullValues: const ['from', 'to'],
  );
  return DueReport(
    from: json['from'] as String?,
    to: json['to'] as String?,
    currencies: (json['currencies'] as List<dynamic>?)
        ?.map((e) => DueCurrency.fromJson(e as Map<String, dynamic>))
        .toList(),
    bills: (json['bills'] as List<dynamic>?)
        ?.map((e) => DueBillRow.fromJson(e as Map<String, dynamic>))
        .toList(),
    renewals: (json['renewals'] as List<dynamic>?)
        ?.map((e) => DueRenewalRow.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$DueReportToJson(DueReport instance) => <String, dynamic>{
  'from': ?instance.from,
  'to': ?instance.to,
  'currencies': ?instance.currencies?.map((e) => e.toJson()).toList(),
  'bills': ?instance.bills?.map((e) => e.toJson()).toList(),
  'renewals': ?instance.renewals?.map((e) => e.toJson()).toList(),
};
