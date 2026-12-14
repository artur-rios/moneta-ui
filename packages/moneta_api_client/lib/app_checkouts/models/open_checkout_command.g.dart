// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_checkout_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenCheckoutCommand _$OpenCheckoutCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'priceId',
      'quantity',
      'couponCode',
      'customerId',
      'email',
      'reference',
      'metadata',
      'expiresAt',
      'successUrl',
      'cancelUrl',
    ],
  );
  return OpenCheckoutCommand(
    priceId: json['priceId'] as String?,
    quantity: OpenCheckoutCommand._read_quantity(json['quantity']),
    couponCode: json['couponCode'] as String?,
    customerId: json['customerId'] as String?,
    email: json['email'] as String?,
    reference: json['reference'] as String?,
    metadata: (json['metadata'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    expiresAt: OpenCheckoutCommand._read_expiresAt(json['expiresAt']),
    successUrl: json['successUrl'] as String?,
    cancelUrl: json['cancelUrl'] as String?,
  );
}

Map<String, dynamic> _$OpenCheckoutCommandToJson(
  OpenCheckoutCommand instance,
) => <String, dynamic>{
  'priceId': ?instance.priceId,
  'quantity': ?OpenCheckoutCommand._write_quantity(instance.quantity),
  'couponCode': ?instance.couponCode,
  'customerId': ?instance.customerId,
  'email': ?instance.email,
  'reference': ?instance.reference,
  'metadata': ?instance.metadata,
  'expiresAt': ?OpenCheckoutCommand._write_expiresAt(instance.expiresAt),
  'successUrl': ?instance.successUrl,
  'cancelUrl': ?instance.cancelUrl,
};
