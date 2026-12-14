// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_checkout_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayCheckoutCommand _$PayCheckoutCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['entryToken']);
  return PayCheckoutCommand(entryToken: json['entryToken'] as String?);
}

Map<String, dynamic> _$PayCheckoutCommandToJson(PayCheckoutCommand instance) =>
    <String, dynamic>{'entryToken': ?instance.entryToken};
