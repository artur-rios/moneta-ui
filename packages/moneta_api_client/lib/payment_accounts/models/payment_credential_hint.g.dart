// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_credential_hint.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCredentialHint _$PaymentCredentialHintFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'label', 'secret', 'shown'],
    disallowNullValues: const ['secret'],
  );
  return PaymentCredentialHint(
    name: json['name'] as String?,
    label: json['label'] as String?,
    secret: json['secret'] as bool?,
    shown: json['shown'] as String?,
  );
}

Map<String, dynamic> _$PaymentCredentialHintToJson(
  PaymentCredentialHint instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'label': ?instance.label,
  'secret': ?instance.secret,
  'shown': ?instance.shown,
};
