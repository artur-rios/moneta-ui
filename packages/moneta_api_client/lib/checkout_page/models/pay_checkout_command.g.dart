// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_checkout_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayCheckoutCommand _$PayCheckoutCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['method', 'entryToken']);
  return PayCheckoutCommand(
    method: PayCheckoutCommand._read_method(json['method']),
    entryToken: json['entryToken'] as String?,
  );
}

Map<String, dynamic> _$PayCheckoutCommandToJson(PayCheckoutCommand instance) =>
    <String, dynamic>{
      'method': ?PayCheckoutCommand._write_method(instance.method),
      'entryToken': ?instance.entryToken,
    };
