// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'failed_payment_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FailedPaymentRow _$FailedPaymentRowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'paymentId',
      'billId',
      'customerId',
      'customerName',
      'customerEmail',
      'currency',
      'amount',
      'failureKind',
      'createdAt',
    ],
    disallowNullValues: const [
      'paymentId',
      'billId',
      'customerId',
      'amount',
      'createdAt',
    ],
  );
  return FailedPaymentRow(
    paymentId: json['paymentId'] as String?,
    billId: json['billId'] as String?,
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    customerEmail: json['customerEmail'] as String?,
    currency: json['currency'] as String?,
    amount: FailedPaymentRow._read_amount(json['amount']),
    failureKind: FailedPaymentRow._read_failureKind(json['failureKind']),
    createdAt: FailedPaymentRow._read_createdAt(json['createdAt']),
  );
}

Map<String, dynamic> _$FailedPaymentRowToJson(FailedPaymentRow instance) =>
    <String, dynamic>{
      'paymentId': ?instance.paymentId,
      'billId': ?instance.billId,
      'customerId': ?instance.customerId,
      'customerName': ?instance.customerName,
      'customerEmail': ?instance.customerEmail,
      'currency': ?instance.currency,
      'amount': ?FailedPaymentRow._write_amount(instance.amount),
      'failureKind': ?FailedPaymentRow._write_failureKind(instance.failureKind),
      'createdAt': ?FailedPaymentRow._write_createdAt(instance.createdAt),
    };
