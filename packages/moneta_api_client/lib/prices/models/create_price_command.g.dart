// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_price_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatePriceCommand _$CreatePriceCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'amountBrl',
      'amountUsd',
      'interval',
      'trialDays',
      'perSeat',
    ],
  );
  return CreatePriceCommand(
    amountBrl: CreatePriceCommand._read_amountBrl(json['amountBrl']),
    amountUsd: CreatePriceCommand._read_amountUsd(json['amountUsd']),
    interval: json['interval'] as String?,
    trialDays: CreatePriceCommand._read_trialDays(json['trialDays']),
    perSeat: json['perSeat'] as bool?,
  );
}

Map<String, dynamic> _$CreatePriceCommandToJson(CreatePriceCommand instance) =>
    <String, dynamic>{
      'amountBrl': ?CreatePriceCommand._write_amountBrl(instance.amountBrl),
      'amountUsd': ?CreatePriceCommand._write_amountUsd(instance.amountUsd),
      'interval': ?instance.interval,
      'trialDays': ?CreatePriceCommand._write_trialDays(instance.trialDays),
      'perSeat': ?instance.perSeat,
    };
