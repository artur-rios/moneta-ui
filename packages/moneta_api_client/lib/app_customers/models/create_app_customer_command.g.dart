// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_app_customer_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateAppCustomerCommand _$CreateAppCustomerCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'email',
      'name',
      'billingCountry',
      'taxNumber',
      'reference',
    ],
  );
  return CreateAppCustomerCommand(
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    taxNumber: json['taxNumber'] as String?,
    reference: json['reference'] as String?,
  );
}

Map<String, dynamic> _$CreateAppCustomerCommandToJson(
  CreateAppCustomerCommand instance,
) => <String, dynamic>{
  'email': ?instance.email,
  'name': ?instance.name,
  'billingCountry': ?instance.billingCountry,
  'taxNumber': ?instance.taxNumber,
  'reference': ?instance.reference,
};
