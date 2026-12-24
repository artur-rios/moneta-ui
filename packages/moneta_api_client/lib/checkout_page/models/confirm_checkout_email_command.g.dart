// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'confirm_checkout_email_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConfirmCheckoutEmailCommand _$ConfirmCheckoutEmailCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['code']);
  return ConfirmCheckoutEmailCommand(code: json['code'] as String?);
}

Map<String, dynamic> _$ConfirmCheckoutEmailCommandToJson(
  ConfirmCheckoutEmailCommand instance,
) => <String, dynamic>{'code': ?instance.code};
