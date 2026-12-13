// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_coupon_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCouponCommand _$CreateCouponCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'code',
      'percentOff',
      'amountOff',
      'currency',
      'duration',
      'durationPeriods',
      'expiresAt',
      'maxUses',
      'products',
    ],
  );
  return CreateCouponCommand(
    code: json['code'] as String?,
    percentOff: json['percentOff'] as num?,
    amountOff: CreateCouponCommand._read_amountOff(json['amountOff']),
    currency: json['currency'] as String?,
    duration: json['duration'] as String?,
    durationPeriods: CreateCouponCommand._read_durationPeriods(
      json['durationPeriods'],
    ),
    expiresAt: CreateCouponCommand._read_expiresAt(json['expiresAt']),
    maxUses: CreateCouponCommand._read_maxUses(json['maxUses']),
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
  );
}

Map<String, dynamic> _$CreateCouponCommandToJson(
  CreateCouponCommand instance,
) => <String, dynamic>{
  'code': ?instance.code,
  'percentOff': ?instance.percentOff,
  'amountOff': ?CreateCouponCommand._write_amountOff(instance.amountOff),
  'currency': ?instance.currency,
  'duration': ?instance.duration,
  'durationPeriods': ?CreateCouponCommand._write_durationPeriods(
    instance.durationPeriods,
  ),
  'expiresAt': ?CreateCouponCommand._write_expiresAt(instance.expiresAt),
  'maxUses': ?CreateCouponCommand._write_maxUses(instance.maxUses),
  'products': ?instance.products,
};
