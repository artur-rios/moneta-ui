// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'apply_checkout_coupon_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApplyCheckoutCouponCommand _$ApplyCheckoutCouponCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['code']);
  return ApplyCheckoutCouponCommand(code: json['code'] as String?);
}

Map<String, dynamic> _$ApplyCheckoutCouponCommandToJson(
  ApplyCheckoutCouponCommand instance,
) => <String, dynamic>{'code': ?instance.code};
