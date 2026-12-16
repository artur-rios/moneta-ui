// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_bill_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayBillCommand _$PayBillCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['entryToken']);
  return PayBillCommand(entryToken: json['entryToken'] as String?);
}

Map<String, dynamic> _$PayBillCommandToJson(PayBillCommand instance) =>
    <String, dynamic>{'entryToken': ?instance.entryToken};
