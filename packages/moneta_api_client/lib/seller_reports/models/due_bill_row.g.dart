// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'due_bill_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DueBillRow _$DueBillRowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'billId',
      'customerId',
      'customerName',
      'customerEmail',
      'currency',
      'total',
      'dueAt',
    ],
    disallowNullValues: const ['billId', 'customerId', 'total', 'dueAt'],
  );
  return DueBillRow(
    billId: json['billId'] as String?,
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    customerEmail: json['customerEmail'] as String?,
    currency: json['currency'] as String?,
    total: DueBillRow._read_total(json['total']),
    dueAt: DueBillRow._read_dueAt(json['dueAt']),
  );
}

Map<String, dynamic> _$DueBillRowToJson(DueBillRow instance) =>
    <String, dynamic>{
      'billId': ?instance.billId,
      'customerId': ?instance.customerId,
      'customerName': ?instance.customerName,
      'customerEmail': ?instance.customerEmail,
      'currency': ?instance.currency,
      'total': ?DueBillRow._write_total(instance.total),
      'dueAt': ?DueBillRow._write_dueAt(instance.dueAt),
    };
