// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_customer_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerCustomerView _$SellerCustomerViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'name',
      'billingCountry',
      'reference',
      'createdAt',
      'deletedAt',
    ],
    disallowNullValues: const ['id', 'createdAt'],
  );
  return SellerCustomerView(
    id: json['id'] as String?,
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    reference: json['reference'] as String?,
    createdAt: SellerCustomerView._read_createdAt(json['createdAt']),
    deletedAt: SellerCustomerView._read_deletedAt(json['deletedAt']),
  );
}

Map<String, dynamic> _$SellerCustomerViewToJson(SellerCustomerView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'email': ?instance.email,
      'name': ?instance.name,
      'billingCountry': ?instance.billingCountry,
      'reference': ?instance.reference,
      'createdAt': ?SellerCustomerView._write_createdAt(instance.createdAt),
      'deletedAt': ?SellerCustomerView._write_deletedAt(instance.deletedAt),
    };
