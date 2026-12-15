// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_customer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiptCustomer _$ReceiptCustomerFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'email', 'country', 'taxNumber'],
  );
  return ReceiptCustomer(
    name: json['name'] as String?,
    email: json['email'] as String?,
    country: json['country'] as String?,
    taxNumber: json['taxNumber'] as String?,
  );
}

Map<String, dynamic> _$ReceiptCustomerToJson(ReceiptCustomer instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'email': ?instance.email,
      'country': ?instance.country,
      'taxNumber': ?instance.taxNumber,
    };
