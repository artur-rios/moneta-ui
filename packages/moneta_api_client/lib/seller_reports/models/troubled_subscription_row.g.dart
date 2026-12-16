// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'troubled_subscription_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TroubledSubscriptionRow _$TroubledSubscriptionRowFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'subscriptionId',
      'customerId',
      'customerName',
      'customerEmail',
      'productName',
      'state',
      'currency',
      'currentPeriodEnd',
      'suspendedAt',
    ],
    disallowNullValues: const [
      'subscriptionId',
      'customerId',
      'state',
      'currentPeriodEnd',
    ],
  );
  return TroubledSubscriptionRow(
    subscriptionId: json['subscriptionId'] as String?,
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    customerEmail: json['customerEmail'] as String?,
    productName: json['productName'] as String?,
    state: TroubledSubscriptionRow._read_state(json['state']),
    currency: json['currency'] as String?,
    currentPeriodEnd: TroubledSubscriptionRow._read_currentPeriodEnd(
      json['currentPeriodEnd'],
    ),
    suspendedAt: TroubledSubscriptionRow._read_suspendedAt(json['suspendedAt']),
  );
}

Map<String, dynamic> _$TroubledSubscriptionRowToJson(
  TroubledSubscriptionRow instance,
) => <String, dynamic>{
  'subscriptionId': ?instance.subscriptionId,
  'customerId': ?instance.customerId,
  'customerName': ?instance.customerName,
  'customerEmail': ?instance.customerEmail,
  'productName': ?instance.productName,
  'state': ?TroubledSubscriptionRow._write_state(instance.state),
  'currency': ?instance.currency,
  'currentPeriodEnd': ?TroubledSubscriptionRow._write_currentPeriodEnd(
    instance.currentPeriodEnd,
  ),
  'suspendedAt': ?TroubledSubscriptionRow._write_suspendedAt(
    instance.suspendedAt,
  ),
};
