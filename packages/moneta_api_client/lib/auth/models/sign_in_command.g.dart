// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignInCommand _$SignInCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['email', 'password']);
  return SignInCommand(
    email: json['email'] as String?,
    password: json['password'] as String?,
  );
}

Map<String, dynamic> _$SignInCommandToJson(SignInCommand instance) =>
    <String, dynamic>{'email': ?instance.email, 'password': ?instance.password};
