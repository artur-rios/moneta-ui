// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_bill.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiptBill _$ReceiptBillFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'reason',
      'currency',
      'total',
      'paidAt',
      'periodStart',
      'periodEnd',
      'lines',
    ],
    disallowNullValues: const ['id', 'reason', 'total', 'paidAt'],
  );
  return ReceiptBill(
    id: json['id'] as String?,
    reason: ReceiptBill._read_reason(json['reason']),
    currency: json['currency'] as String?,
    total: ReceiptBill._read_total(json['total']),
    paidAt: ReceiptBill._read_paidAt(json['paidAt']),
    periodStart: ReceiptBill._read_periodStart(json['periodStart']),
    periodEnd: ReceiptBill._read_periodEnd(json['periodEnd']),
    lines: (json['lines'] as List<dynamic>?)
        ?.map((e) => ReceiptLine.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$ReceiptBillToJson(ReceiptBill instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'reason': ?ReceiptBill._write_reason(instance.reason),
      'currency': ?instance.currency,
      'total': ?ReceiptBill._write_total(instance.total),
      'paidAt': ?ReceiptBill._write_paidAt(instance.paidAt),
      'periodStart': ?ReceiptBill._write_periodStart(instance.periodStart),
      'periodEnd': ?ReceiptBill._write_periodEnd(instance.periodEnd),
      'lines': ?instance.lines?.map((e) => e.toJson()).toList(),
    };
