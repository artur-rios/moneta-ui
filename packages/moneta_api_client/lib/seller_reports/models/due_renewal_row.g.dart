// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'due_renewal_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DueRenewalRow _$DueRenewalRowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'subscriptionId',
      'customerId',
      'customerName',
      'customerEmail',
      'productName',
      'currency',
      'amount',
      'renewsAt',
    ],
    disallowNullValues: const [
      'subscriptionId',
      'customerId',
      'amount',
      'renewsAt',
    ],
  );
  return DueRenewalRow(
    subscriptionId: json['subscriptionId'] as String?,
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    customerEmail: json['customerEmail'] as String?,
    productName: json['productName'] as String?,
    currency: json['currency'] as String?,
    amount: DueRenewalRow._read_amount(json['amount']),
    renewsAt: DueRenewalRow._read_renewsAt(json['renewsAt']),
  );
}

Map<String, dynamic> _$DueRenewalRowToJson(DueRenewalRow instance) =>
    <String, dynamic>{
      'subscriptionId': ?instance.subscriptionId,
      'customerId': ?instance.customerId,
      'customerName': ?instance.customerName,
      'customerEmail': ?instance.customerEmail,
      'productName': ?instance.productName,
      'currency': ?instance.currency,
      'amount': ?DueRenewalRow._write_amount(instance.amount),
      'renewsAt': ?DueRenewalRow._write_renewsAt(instance.renewsAt),
    };
