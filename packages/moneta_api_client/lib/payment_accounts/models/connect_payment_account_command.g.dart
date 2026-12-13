// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_payment_account_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectPaymentAccountCommand _$ConnectPaymentAccountCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['company', 'credentials']);
  return ConnectPaymentAccountCommand(
    company: json['company'] as String?,
    credentials: (json['credentials'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String?),
    ),
  );
}

Map<String, dynamic> _$ConnectPaymentAccountCommandToJson(
  ConnectPaymentAccountCommand instance,
) => <String, dynamic>{
  'company': ?instance.company,
  'credentials': ?instance.credentials,
};
