// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_customer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedCustomer _$ExportedCustomerFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'name',
      'billingCountry',
      'taxNumber',
      'reference',
      'createdAt',
      'deletedAt',
    ],
    disallowNullValues: const ['id', 'createdAt'],
  );
  return ExportedCustomer(
    id: json['id'] as String?,
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    taxNumber: json['taxNumber'] as String?,
    reference: json['reference'] as String?,
    createdAt: ExportedCustomer._read_createdAt(json['createdAt']),
    deletedAt: ExportedCustomer._read_deletedAt(json['deletedAt']),
  );
}

Map<String, dynamic> _$ExportedCustomerToJson(ExportedCustomer instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'email': ?instance.email,
      'name': ?instance.name,
      'billingCountry': ?instance.billingCountry,
      'taxNumber': ?instance.taxNumber,
      'reference': ?instance.reference,
      'createdAt': ?ExportedCustomer._write_createdAt(instance.createdAt),
      'deletedAt': ?ExportedCustomer._write_deletedAt(instance.deletedAt),
    };
