// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_price_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppPriceView _$AppPriceViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'productId',
      'amounts',
      'interval',
      'trialDays',
      'perSeat',
    ],
    disallowNullValues: const ['id', 'productId', 'perSeat'],
  );
  return AppPriceView(
    id: json['id'] as String?,
    productId: json['productId'] as String?,
    amounts: (json['amounts'] as List<dynamic>?)
        ?.map((e) => AppAmount.fromJson(e as Map<String, dynamic>))
        .toList(),
    interval: AppPriceView._read_interval(json['interval']),
    trialDays: AppPriceView._read_trialDays(json['trialDays']),
    perSeat: json['perSeat'] as bool?,
  );
}

Map<String, dynamic> _$AppPriceViewToJson(AppPriceView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'productId': ?instance.productId,
      'amounts': ?instance.amounts?.map((e) => e.toJson()).toList(),
      'interval': ?AppPriceView._write_interval(instance.interval),
      'trialDays': ?AppPriceView._write_trialDays(instance.trialDays),
      'perSeat': ?instance.perSeat,
    };
