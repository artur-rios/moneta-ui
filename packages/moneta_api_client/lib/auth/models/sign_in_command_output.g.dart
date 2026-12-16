// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignInCommandOutput _$SignInCommandOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'token',
      'expiresAt',
      'role',
      'requiresTwoFactor',
      'challengeToken',
      'availableMethods',
    ],
    disallowNullValues: const ['requiresTwoFactor'],
  );
  return SignInCommandOutput(
    token: json['token'] as String?,
    expiresAt: SignInCommandOutput._read_expiresAt(json['expiresAt']),
    role: SignInCommandOutput._read_role(json['role']),
    requiresTwoFactor: json['requiresTwoFactor'] as bool?,
    challengeToken: json['challengeToken'] as String?,
    availableMethods: (json['availableMethods'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
  );
}

Map<String, dynamic> _$SignInCommandOutputToJson(
  SignInCommandOutput instance,
) => <String, dynamic>{
  'token': ?instance.token,
  'expiresAt': ?SignInCommandOutput._write_expiresAt(instance.expiresAt),
  'role': ?SignInCommandOutput._write_role(instance.role),
  'requiresTwoFactor': ?instance.requiresTwoFactor,
  'challengeToken': ?instance.challengeToken,
  'availableMethods': ?instance.availableMethods,
};
