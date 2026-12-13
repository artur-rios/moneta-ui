// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'replace_payment_credentials_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReplacePaymentCredentialsCommand _$ReplacePaymentCredentialsCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['credentials']);
  return ReplacePaymentCredentialsCommand(
    credentials: (json['credentials'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String?),
    ),
  );
}

Map<String, dynamic> _$ReplacePaymentCredentialsCommandToJson(
  ReplacePaymentCredentialsCommand instance,
) => <String, dynamic>{'credentials': ?instance.credentials};
