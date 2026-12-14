// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_bill_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppBillView _$AppBillViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'customerId',
      'subscriptionId',
      'reason',
      'currency',
      'total',
      'dueAt',
      'state',
      'paidAt',
      'periodStart',
      'periodEnd',
      'lines',
    ],
    disallowNullValues: const [
      'id',
      'customerId',
      'reason',
      'total',
      'dueAt',
      'state',
    ],
  );
  return AppBillView(
    id: json['id'] as String?,
    customerId: json['customerId'] as String?,
    subscriptionId: json['subscriptionId'] as String?,
    reason: AppBillView._read_reason(json['reason']),
    currency: json['currency'] as String?,
    total: AppBillView._read_total(json['total']),
    dueAt: AppBillView._read_dueAt(json['dueAt']),
    state: AppBillView._read_state(json['state']),
    paidAt: AppBillView._read_paidAt(json['paidAt']),
    periodStart: AppBillView._read_periodStart(json['periodStart']),
    periodEnd: AppBillView._read_periodEnd(json['periodEnd']),
    lines: (json['lines'] as List<dynamic>?)
        ?.map((e) => AppBillLine.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$AppBillViewToJson(AppBillView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'customerId': ?instance.customerId,
      'subscriptionId': ?instance.subscriptionId,
      'reason': ?AppBillView._write_reason(instance.reason),
      'currency': ?instance.currency,
      'total': ?AppBillView._write_total(instance.total),
      'dueAt': ?AppBillView._write_dueAt(instance.dueAt),
      'state': ?AppBillView._write_state(instance.state),
      'paidAt': ?AppBillView._write_paidAt(instance.paidAt),
      'periodStart': ?AppBillView._write_periodStart(instance.periodStart),
      'periodEnd': ?AppBillView._write_periodEnd(instance.periodEnd),
      'lines': ?instance.lines?.map((e) => e.toJson()).toList(),
    };
