// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_password_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResetPasswordCommand _$ResetPasswordCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['token', 'password']);
  return ResetPasswordCommand(
    token: json['token'] as String?,
    password: json['password'] as String?,
  );
}

Map<String, dynamic> _$ResetPasswordCommandToJson(
  ResetPasswordCommand instance,
) => <String, dynamic>{
  'token': ?instance.token,
  'password': ?instance.password,
};
