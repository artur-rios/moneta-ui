// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponView _$CouponViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'code',
      'percentOff',
      'amountOff',
      'currency',
      'duration',
      'durationPeriods',
      'expiresAt',
      'maxUses',
      'uses',
      'archivedAt',
      'products',
    ],
    disallowNullValues: const ['id', 'duration', 'uses'],
  );
  return CouponView(
    id: json['id'] as String?,
    code: json['code'] as String?,
    percentOff: json['percentOff'] as num?,
    amountOff: CouponView._read_amountOff(json['amountOff']),
    currency: json['currency'] as String?,
    duration: CouponView._read_duration(json['duration']),
    durationPeriods: CouponView._read_durationPeriods(json['durationPeriods']),
    expiresAt: CouponView._read_expiresAt(json['expiresAt']),
    maxUses: CouponView._read_maxUses(json['maxUses']),
    uses: CouponView._read_uses(json['uses']),
    archivedAt: CouponView._read_archivedAt(json['archivedAt']),
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
  );
}

Map<String, dynamic> _$CouponViewToJson(CouponView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'code': ?instance.code,
      'percentOff': ?instance.percentOff,
      'amountOff': ?CouponView._write_amountOff(instance.amountOff),
      'currency': ?instance.currency,
      'duration': ?CouponView._write_duration(instance.duration),
      'durationPeriods': ?CouponView._write_durationPeriods(
        instance.durationPeriods,
      ),
      'expiresAt': ?CouponView._write_expiresAt(instance.expiresAt),
      'maxUses': ?CouponView._write_maxUses(instance.maxUses),
      'uses': ?CouponView._write_uses(instance.uses),
      'archivedAt': ?CouponView._write_archivedAt(instance.archivedAt),
      'products': ?instance.products,
    };
