// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_amount.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppAmount _$AppAmountFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['currency', 'amount'],
    disallowNullValues: const ['amount'],
  );
  return AppAmount(
    currency: json['currency'] as String?,
    amount: AppAmount._read_amount(json['amount']),
  );
}

Map<String, dynamic> _$AppAmountToJson(AppAmount instance) => <String, dynamic>{
  'currency': ?instance.currency,
  'amount': ?AppAmount._write_amount(instance.amount),
};
