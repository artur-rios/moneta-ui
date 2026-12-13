// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupons_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponsQueryOutput _$CouponsQueryOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['coupons']);
  return CouponsQueryOutput(
    coupons: (json['coupons'] as List<dynamic>?)
        ?.map((e) => CouponView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$CouponsQueryOutputToJson(CouponsQueryOutput instance) =>
    <String, dynamic>{
      'coupons': ?instance.coupons?.map((e) => e.toJson()).toList(),
    };
