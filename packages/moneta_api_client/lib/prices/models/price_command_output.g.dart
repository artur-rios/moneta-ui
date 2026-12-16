// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceCommandOutput _$PriceCommandOutputFromJson(Map<String, dynamic> json) {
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
  return PriceCommandOutput(
    id: json['id'] as String?,
    productId: json['productId'] as String?,
    amountBrl: PriceCommandOutput._read_amountBrl(json['amountBrl']),
    amountUsd: PriceCommandOutput._read_amountUsd(json['amountUsd']),
    interval: PriceCommandOutput._read_interval(json['interval']),
    trialDays: PriceCommandOutput._read_trialDays(json['trialDays']),
    perSeat: json['perSeat'] as bool?,
    usedAt: PriceCommandOutput._read_usedAt(json['usedAt']),
    archivedAt: PriceCommandOutput._read_archivedAt(json['archivedAt']),
  );
}

Map<String, dynamic> _$PriceCommandOutputToJson(PriceCommandOutput instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'productId': ?instance.productId,
      'amountBrl': ?PriceCommandOutput._write_amountBrl(instance.amountBrl),
      'amountUsd': ?PriceCommandOutput._write_amountUsd(instance.amountUsd),
      'interval': ?PriceCommandOutput._write_interval(instance.interval),
      'trialDays': ?PriceCommandOutput._write_trialDays(instance.trialDays),
      'perSeat': ?instance.perSeat,
      'usedAt': ?PriceCommandOutput._write_usedAt(instance.usedAt),
      'archivedAt': ?PriceCommandOutput._write_archivedAt(instance.archivedAt),
    };
