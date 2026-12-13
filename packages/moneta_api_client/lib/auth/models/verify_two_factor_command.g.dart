// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_two_factor_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyTwoFactorCommand _$VerifyTwoFactorCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['challengeToken', 'code', 'recoveryCode'],
  );
  return VerifyTwoFactorCommand(
    challengeToken: json['challengeToken'] as String?,
    code: json['code'] as String?,
    recoveryCode: json['recoveryCode'] as String?,
  );
}

Map<String, dynamic> _$VerifyTwoFactorCommandToJson(
  VerifyTwoFactorCommand instance,
) => <String, dynamic>{
  'challengeToken': ?instance.challengeToken,
  'code': ?instance.code,
  'recoveryCode': ?instance.recoveryCode,
};
