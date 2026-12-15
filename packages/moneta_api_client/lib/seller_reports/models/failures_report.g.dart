// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'failures_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FailuresReport _$FailuresReportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['from', 'to', 'failedPayments', 'subscriptions'],
    disallowNullValues: const ['from', 'to'],
  );
  return FailuresReport(
    from: json['from'] as String?,
    to: json['to'] as String?,
    failedPayments: (json['failedPayments'] as List<dynamic>?)
        ?.map((e) => FailedPaymentRow.fromJson(e as Map<String, dynamic>))
        .toList(),
    subscriptions: (json['subscriptions'] as List<dynamic>?)
        ?.map(
          (e) => TroubledSubscriptionRow.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic> _$FailuresReportToJson(
  FailuresReport instance,
) => <String, dynamic>{
  'from': ?instance.from,
  'to': ?instance.to,
  'failedPayments': ?instance.failedPayments?.map((e) => e.toJson()).toList(),
  'subscriptions': ?instance.subscriptions?.map((e) => e.toJson()).toList(),
};
