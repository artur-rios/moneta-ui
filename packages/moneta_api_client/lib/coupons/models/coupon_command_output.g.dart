// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponCommandOutput _$CouponCommandOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['coupon']);
  return CouponCommandOutput(
    coupon: json['coupon'] == null
        ? null
        : CouponView.fromJson(json['coupon'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$CouponCommandOutputToJson(
  CouponCommandOutput instance,
) => <String, dynamic>{'coupon': ?instance.coupon?.toJson()};
