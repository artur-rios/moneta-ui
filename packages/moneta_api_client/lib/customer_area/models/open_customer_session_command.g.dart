// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_customer_session_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenCustomerSessionCommand _$OpenCustomerSessionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['token']);
  return OpenCustomerSessionCommand(token: json['token'] as String?);
}

Map<String, dynamic> _$OpenCustomerSessionCommandToJson(
  OpenCustomerSessionCommand instance,
) => <String, dynamic>{'token': ?instance.token};
