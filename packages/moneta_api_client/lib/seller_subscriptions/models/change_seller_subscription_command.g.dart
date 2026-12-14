// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_seller_subscription_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeSellerSubscriptionCommand _$ChangeSellerSubscriptionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['priceId', 'quantity', 'couponCode', 'removeCoupon'],
    disallowNullValues: const ['removeCoupon'],
  );
  return ChangeSellerSubscriptionCommand(
    priceId: json['priceId'] as String?,
    quantity: ChangeSellerSubscriptionCommand._read_quantity(json['quantity']),
    couponCode: json['couponCode'] as String?,
    removeCoupon: json['removeCoupon'] as bool?,
  );
}

Map<String, dynamic> _$ChangeSellerSubscriptionCommandToJson(
  ChangeSellerSubscriptionCommand instance,
) => <String, dynamic>{
  'priceId': ?instance.priceId,
  'quantity': ?ChangeSellerSubscriptionCommand._write_quantity(
    instance.quantity,
  ),
  'couponCode': ?instance.couponCode,
  'removeCoupon': ?instance.removeCoupon,
};
