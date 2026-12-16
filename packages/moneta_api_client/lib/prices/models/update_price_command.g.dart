// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_price_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdatePriceCommand _$UpdatePriceCommandFromJson(Map<String, dynamic> json) {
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
  return UpdatePriceCommand(
    amountBrl: UpdatePriceCommand._read_amountBrl(json['amountBrl']),
    amountUsd: UpdatePriceCommand._read_amountUsd(json['amountUsd']),
    interval: json['interval'] as String?,
    trialDays: UpdatePriceCommand._read_trialDays(json['trialDays']),
    perSeat: json['perSeat'] as bool?,
  );
}

Map<String, dynamic> _$UpdatePriceCommandToJson(UpdatePriceCommand instance) =>
    <String, dynamic>{
      'amountBrl': ?UpdatePriceCommand._write_amountBrl(instance.amountBrl),
      'amountUsd': ?UpdatePriceCommand._write_amountUsd(instance.amountUsd),
      'interval': ?instance.interval,
      'trialDays': ?UpdatePriceCommand._write_trialDays(instance.trialDays),
      'perSeat': ?instance.perSeat,
    };
