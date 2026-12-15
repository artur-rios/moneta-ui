// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_subscription_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSubscriptionView _$AppSubscriptionViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'customerId',
      'priceId',
      'quantity',
      'couponCode',
      'currency',
      'state',
      'givesAccess',
      'currentPeriodStart',
      'currentPeriodEnd',
      'trialEnd',
      'cancelAtPeriodEnd',
      'canceledAt',
      'suspendedAt',
      'scheduledPriceId',
      'scheduledQuantity',
      'metadata',
    ],
    disallowNullValues: const [
      'id',
      'customerId',
      'priceId',
      'quantity',
      'state',
      'givesAccess',
      'currentPeriodStart',
      'currentPeriodEnd',
      'cancelAtPeriodEnd',
    ],
  );
  return AppSubscriptionView(
    id: json['id'] as String?,
    customerId: json['customerId'] as String?,
    priceId: json['priceId'] as String?,
    quantity: AppSubscriptionView._read_quantity(json['quantity']),
    couponCode: json['couponCode'] as String?,
    currency: json['currency'] as String?,
    state: AppSubscriptionView._read_state(json['state']),
    givesAccess: json['givesAccess'] as bool?,
    currentPeriodStart: AppSubscriptionView._read_currentPeriodStart(
      json['currentPeriodStart'],
    ),
    currentPeriodEnd: AppSubscriptionView._read_currentPeriodEnd(
      json['currentPeriodEnd'],
    ),
    trialEnd: AppSubscriptionView._read_trialEnd(json['trialEnd']),
    cancelAtPeriodEnd: json['cancelAtPeriodEnd'] as bool?,
    canceledAt: AppSubscriptionView._read_canceledAt(json['canceledAt']),
    suspendedAt: AppSubscriptionView._read_suspendedAt(json['suspendedAt']),
    scheduledPriceId: json['scheduledPriceId'] as String?,
    scheduledQuantity: AppSubscriptionView._read_scheduledQuantity(
      json['scheduledQuantity'],
    ),
    metadata: (json['metadata'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
  );
}

Map<String, dynamic> _$AppSubscriptionViewToJson(
  AppSubscriptionView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'customerId': ?instance.customerId,
  'priceId': ?instance.priceId,
  'quantity': ?AppSubscriptionView._write_quantity(instance.quantity),
  'couponCode': ?instance.couponCode,
  'currency': ?instance.currency,
  'state': ?AppSubscriptionView._write_state(instance.state),
  'givesAccess': ?instance.givesAccess,
  'currentPeriodStart': ?AppSubscriptionView._write_currentPeriodStart(
    instance.currentPeriodStart,
  ),
  'currentPeriodEnd': ?AppSubscriptionView._write_currentPeriodEnd(
    instance.currentPeriodEnd,
  ),
  'trialEnd': ?AppSubscriptionView._write_trialEnd(instance.trialEnd),
  'cancelAtPeriodEnd': ?instance.cancelAtPeriodEnd,
  'canceledAt': ?AppSubscriptionView._write_canceledAt(instance.canceledAt),
  'suspendedAt': ?AppSubscriptionView._write_suspendedAt(instance.suspendedAt),
  'scheduledPriceId': ?instance.scheduledPriceId,
  'scheduledQuantity': ?AppSubscriptionView._write_scheduledQuantity(
    instance.scheduledQuantity,
  ),
  'metadata': ?instance.metadata,
};
