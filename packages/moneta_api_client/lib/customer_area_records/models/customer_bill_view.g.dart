// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_bill_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerBillView _$CustomerBillViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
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
      'payments',
      'payable',
      'receiptId',
      'receiptNumber',
    ],
    disallowNullValues: const [
      'id',
      'reason',
      'total',
      'dueAt',
      'state',
      'payable',
    ],
  );
  return CustomerBillView(
    id: json['id'] as String?,
    subscriptionId: json['subscriptionId'] as String?,
    reason: CustomerBillView._read_reason(json['reason']),
    currency: json['currency'] as String?,
    total: CustomerBillView._read_total(json['total']),
    dueAt: CustomerBillView._read_dueAt(json['dueAt']),
    state: CustomerBillView._read_state(json['state']),
    paidAt: CustomerBillView._read_paidAt(json['paidAt']),
    periodStart: CustomerBillView._read_periodStart(json['periodStart']),
    periodEnd: CustomerBillView._read_periodEnd(json['periodEnd']),
    lines: (json['lines'] as List<dynamic>?)
        ?.map((e) => AppBillLine.fromJson(e as Map<String, dynamic>))
        .toList(),
    payments: (json['payments'] as List<dynamic>?)
        ?.map((e) => CustomerPaymentView.fromJson(e as Map<String, dynamic>))
        .toList(),
    payable: json['payable'] as bool?,
    receiptId: json['receiptId'] as String?,
    receiptNumber: CustomerBillView._read_receiptNumber(json['receiptNumber']),
  );
}

Map<String, dynamic> _$CustomerBillViewToJson(CustomerBillView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'subscriptionId': ?instance.subscriptionId,
      'reason': ?CustomerBillView._write_reason(instance.reason),
      'currency': ?instance.currency,
      'total': ?CustomerBillView._write_total(instance.total),
      'dueAt': ?CustomerBillView._write_dueAt(instance.dueAt),
      'state': ?CustomerBillView._write_state(instance.state),
      'paidAt': ?CustomerBillView._write_paidAt(instance.paidAt),
      'periodStart': ?CustomerBillView._write_periodStart(instance.periodStart),
      'periodEnd': ?CustomerBillView._write_periodEnd(instance.periodEnd),
      'lines': ?instance.lines?.map((e) => e.toJson()).toList(),
      'payments': ?instance.payments?.map((e) => e.toJson()).toList(),
      'payable': ?instance.payable,
      'receiptId': ?instance.receiptId,
      'receiptNumber': ?CustomerBillView._write_receiptNumber(
        instance.receiptNumber,
      ),
    };
