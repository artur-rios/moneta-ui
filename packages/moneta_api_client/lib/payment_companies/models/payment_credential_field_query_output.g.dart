// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_credential_field_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCredentialFieldQueryOutput _$PaymentCredentialFieldQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'label', 'secret'],
    disallowNullValues: const ['secret'],
  );
  return PaymentCredentialFieldQueryOutput(
    name: json['name'] as String?,
    label: json['label'] as String?,
    secret: json['secret'] as bool?,
  );
}

Map<String, dynamic> _$PaymentCredentialFieldQueryOutputToJson(
  PaymentCredentialFieldQueryOutput instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'label': ?instance.label,
  'secret': ?instance.secret,
};
