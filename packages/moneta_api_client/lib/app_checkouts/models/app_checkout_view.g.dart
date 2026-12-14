// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_checkout_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCheckoutView _$AppCheckoutViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'url',
      'state',
      'priceId',
      'quantity',
      'couponCode',
      'customerId',
      'email',
      'reference',
      'metadata',
      'currency',
      'total',
      'successUrl',
      'cancelUrl',
      'expiresAt',
      'subscriptionId',
      'billId',
    ],
    disallowNullValues: const [
      'id',
      'state',
      'priceId',
      'quantity',
      'expiresAt',
    ],
  );
  return AppCheckoutView(
    id: json['id'] as String?,
    url: json['url'] as String?,
    state: AppCheckoutView._read_state(json['state']),
    priceId: json['priceId'] as String?,
    quantity: AppCheckoutView._read_quantity(json['quantity']),
    couponCode: json['couponCode'] as String?,
    customerId: json['customerId'] as String?,
    email: json['email'] as String?,
    reference: json['reference'] as String?,
    metadata: (json['metadata'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    currency: json['currency'] as String?,
    total: AppCheckoutView._read_total(json['total']),
    successUrl: json['successUrl'] as String?,
    cancelUrl: json['cancelUrl'] as String?,
    expiresAt: AppCheckoutView._read_expiresAt(json['expiresAt']),
    subscriptionId: json['subscriptionId'] as String?,
    billId: json['billId'] as String?,
  );
}

Map<String, dynamic> _$AppCheckoutViewToJson(AppCheckoutView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'url': ?instance.url,
      'state': ?AppCheckoutView._write_state(instance.state),
      'priceId': ?instance.priceId,
      'quantity': ?AppCheckoutView._write_quantity(instance.quantity),
      'couponCode': ?instance.couponCode,
      'customerId': ?instance.customerId,
      'email': ?instance.email,
      'reference': ?instance.reference,
      'metadata': ?instance.metadata,
      'currency': ?instance.currency,
      'total': ?AppCheckoutView._write_total(instance.total),
      'successUrl': ?instance.successUrl,
      'cancelUrl': ?instance.cancelUrl,
      'expiresAt': ?AppCheckoutView._write_expiresAt(instance.expiresAt),
      'subscriptionId': ?instance.subscriptionId,
      'billId': ?instance.billId,
    };
