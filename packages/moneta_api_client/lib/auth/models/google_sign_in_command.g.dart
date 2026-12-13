// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_sign_in_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleSignInCommand _$GoogleSignInCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['idToken', 'nonce']);
  return GoogleSignInCommand(
    idToken: json['idToken'] as String?,
    nonce: json['nonce'] as String?,
  );
}

Map<String, dynamic> _$GoogleSignInCommandToJson(
  GoogleSignInCommand instance,
) => <String, dynamic>{'idToken': ?instance.idToken, 'nonce': ?instance.nonce};
