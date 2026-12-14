// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_checkout_customer_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetCheckoutCustomerCommand _$SetCheckoutCustomerCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['email', 'name', 'billingCountry', 'taxNumber'],
  );
  return SetCheckoutCustomerCommand(
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    taxNumber: json['taxNumber'] as String?,
  );
}

Map<String, dynamic> _$SetCheckoutCustomerCommandToJson(
  SetCheckoutCustomerCommand instance,
) => <String, dynamic>{
  'email': ?instance.email,
  'name': ?instance.name,
  'billingCountry': ?instance.billingCountry,
  'taxNumber': ?instance.taxNumber,
};
