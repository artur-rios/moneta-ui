// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resend_two_factor_code_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResendTwoFactorCodeCommand _$ResendTwoFactorCodeCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['challengeToken']);
  return ResendTwoFactorCodeCommand(
    challengeToken: json['challengeToken'] as String?,
  );
}

Map<String, dynamic> _$ResendTwoFactorCodeCommandToJson(
  ResendTwoFactorCodeCommand instance,
) => <String, dynamic>{'challengeToken': ?instance.challengeToken};
