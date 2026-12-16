// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceView _$PriceViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'productId',
      'amountBrl',
      'amountUsd',
      'interval',
      'trialDays',
      'perSeat',
      'usedAt',
      'archivedAt',
    ],
    disallowNullValues: const ['id', 'productId', 'perSeat'],
  );
  return PriceView(
    id: json['id'] as String?,
    productId: json['productId'] as String?,
    amountBrl: PriceView._read_amountBrl(json['amountBrl']),
    amountUsd: PriceView._read_amountUsd(json['amountUsd']),
    interval: PriceView._read_interval(json['interval']),
    trialDays: PriceView._read_trialDays(json['trialDays']),
    perSeat: json['perSeat'] as bool?,
    usedAt: PriceView._read_usedAt(json['usedAt']),
    archivedAt: PriceView._read_archivedAt(json['archivedAt']),
  );
}

Map<String, dynamic> _$PriceViewToJson(PriceView instance) => <String, dynamic>{
  'id': ?instance.id,
  'productId': ?instance.productId,
  'amountBrl': ?PriceView._write_amountBrl(instance.amountBrl),
  'amountUsd': ?PriceView._write_amountUsd(instance.amountUsd),
  'interval': ?PriceView._write_interval(instance.interval),
  'trialDays': ?PriceView._write_trialDays(instance.trialDays),
  'perSeat': ?instance.perSeat,
  'usedAt': ?PriceView._write_usedAt(instance.usedAt),
  'archivedAt': ?PriceView._write_archivedAt(instance.archivedAt),
};
