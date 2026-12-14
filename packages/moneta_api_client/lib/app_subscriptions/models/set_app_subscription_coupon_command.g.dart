// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_app_subscription_coupon_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetAppSubscriptionCouponCommand _$SetAppSubscriptionCouponCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['couponCode']);
  return SetAppSubscriptionCouponCommand(
    couponCode: json['couponCode'] as String?,
  );
}

Map<String, dynamic> _$SetAppSubscriptionCouponCommandToJson(
  SetAppSubscriptionCouponCommand instance,
) => <String, dynamic>{'couponCode': ?instance.couponCode};
