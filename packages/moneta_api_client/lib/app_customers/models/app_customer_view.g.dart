// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_customer_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCustomerView _$AppCustomerViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'name',
      'billingCountry',
      'reference',
      'deletedAt',
    ],
    disallowNullValues: const ['id'],
  );
  return AppCustomerView(
    id: json['id'] as String?,
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    reference: json['reference'] as String?,
    deletedAt: AppCustomerView._read_deletedAt(json['deletedAt']),
  );
}

Map<String, dynamic> _$AppCustomerViewToJson(AppCustomerView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'email': ?instance.email,
      'name': ?instance.name,
      'billingCountry': ?instance.billingCountry,
      'reference': ?instance.reference,
      'deletedAt': ?AppCustomerView._write_deletedAt(instance.deletedAt),
    };
