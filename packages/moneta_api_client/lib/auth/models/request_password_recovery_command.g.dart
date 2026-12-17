// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_password_recovery_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestPasswordRecoveryCommand _$RequestPasswordRecoveryCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['email']);
  return RequestPasswordRecoveryCommand(email: json['email'] as String?);
}

Map<String, dynamic> _$RequestPasswordRecoveryCommandToJson(
  RequestPasswordRecoveryCommand instance,
) => <String, dynamic>{'email': ?instance.email};
