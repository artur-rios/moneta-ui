// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_subscription_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSubscriptionView _$CustomerSubscriptionViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'state',
      'productName',
      'priceId',
      'currency',
      'unitAmount',
      'interval',
      'perSeat',
      'quantity',
      'couponCode',
      'currentPeriodStart',
      'currentPeriodEnd',
      'trialEnd',
      'cancelAtPeriodEnd',
      'canceledAt',
      'suspendedAt',
      'nextChargeAt',
      'nextChargeAmount',
      'scheduledChange',
      'defaultMethod',
      'backupMethod',
    ],
    disallowNullValues: const [
      'id',
      'state',
      'priceId',
      'perSeat',
      'quantity',
      'currentPeriodStart',
      'currentPeriodEnd',
      'cancelAtPeriodEnd',
    ],
  );
  return CustomerSubscriptionView(
    id: json['id'] as String?,
    state: CustomerSubscriptionView._read_state(json['state']),
    productName: json['productName'] as String?,
    priceId: json['priceId'] as String?,
    currency: json['currency'] as String?,
    unitAmount: CustomerSubscriptionView._read_unitAmount(json['unitAmount']),
    interval: CustomerSubscriptionView._read_interval(json['interval']),
    perSeat: json['perSeat'] as bool?,
    quantity: CustomerSubscriptionView._read_quantity(json['quantity']),
    couponCode: json['couponCode'] as String?,
    currentPeriodStart: CustomerSubscriptionView._read_currentPeriodStart(
      json['currentPeriodStart'],
    ),
    currentPeriodEnd: CustomerSubscriptionView._read_currentPeriodEnd(
      json['currentPeriodEnd'],
    ),
    trialEnd: CustomerSubscriptionView._read_trialEnd(json['trialEnd']),
    cancelAtPeriodEnd: json['cancelAtPeriodEnd'] as bool?,
    canceledAt: CustomerSubscriptionView._read_canceledAt(json['canceledAt']),
    suspendedAt: CustomerSubscriptionView._read_suspendedAt(
      json['suspendedAt'],
    ),
    nextChargeAt: CustomerSubscriptionView._read_nextChargeAt(
      json['nextChargeAt'],
    ),
    nextChargeAmount: CustomerSubscriptionView._read_nextChargeAmount(
      json['nextChargeAmount'],
    ),
    scheduledChange: json['scheduledChange'] == null
        ? null
        : CustomerScheduledChangeView.fromJson(
            json['scheduledChange'] as Map<String, dynamic>,
          ),
    defaultMethod: json['defaultMethod'] == null
        ? null
        : CustomerMethodView.fromJson(
            json['defaultMethod'] as Map<String, dynamic>,
          ),
    backupMethod: json['backupMethod'] == null
        ? null
        : CustomerMethodView.fromJson(
            json['backupMethod'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$CustomerSubscriptionViewToJson(
  CustomerSubscriptionView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'state': ?CustomerSubscriptionView._write_state(instance.state),
  'productName': ?instance.productName,
  'priceId': ?instance.priceId,
  'currency': ?instance.currency,
  'unitAmount': ?CustomerSubscriptionView._write_unitAmount(
    instance.unitAmount,
  ),
  'interval': ?CustomerSubscriptionView._write_interval(instance.interval),
  'perSeat': ?instance.perSeat,
  'quantity': ?CustomerSubscriptionView._write_quantity(instance.quantity),
  'couponCode': ?instance.couponCode,
  'currentPeriodStart': ?CustomerSubscriptionView._write_currentPeriodStart(
    instance.currentPeriodStart,
  ),
  'currentPeriodEnd': ?CustomerSubscriptionView._write_currentPeriodEnd(
    instance.currentPeriodEnd,
  ),
  'trialEnd': ?CustomerSubscriptionView._write_trialEnd(instance.trialEnd),
  'cancelAtPeriodEnd': ?instance.cancelAtPeriodEnd,
  'canceledAt': ?CustomerSubscriptionView._write_canceledAt(
    instance.canceledAt,
  ),
  'suspendedAt': ?CustomerSubscriptionView._write_suspendedAt(
    instance.suspendedAt,
  ),
  'nextChargeAt': ?CustomerSubscriptionView._write_nextChargeAt(
    instance.nextChargeAt,
  ),
  'nextChargeAmount': ?CustomerSubscriptionView._write_nextChargeAmount(
    instance.nextChargeAmount,
  ),
  'scheduledChange': ?instance.scheduledChange?.toJson(),
  'defaultMethod': ?instance.defaultMethod?.toJson(),
  'backupMethod': ?instance.backupMethod?.toJson(),
};
