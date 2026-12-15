// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_customer_detail_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerCustomerDetailView _$SellerCustomerDetailViewFromJson(
  Map<String, dynamic> json,
) {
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
      'subscriptions',
      'bills',
    ],
    disallowNullValues: const ['id', 'createdAt'],
  );
  return SellerCustomerDetailView(
    id: json['id'] as String?,
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    taxNumber: json['taxNumber'] as String?,
    reference: json['reference'] as String?,
    createdAt: SellerCustomerDetailView._read_createdAt(json['createdAt']),
    deletedAt: SellerCustomerDetailView._read_deletedAt(json['deletedAt']),
    subscriptions: (json['subscriptions'] as List<dynamic>?)
        ?.map(
          (e) => CustomerSubscriptionView.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    bills: (json['bills'] as List<dynamic>?)
        ?.map((e) => CustomerBillView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$SellerCustomerDetailViewToJson(
  SellerCustomerDetailView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?instance.email,
  'name': ?instance.name,
  'billingCountry': ?instance.billingCountry,
  'taxNumber': ?instance.taxNumber,
  'reference': ?instance.reference,
  'createdAt': ?SellerCustomerDetailView._write_createdAt(instance.createdAt),
  'deletedAt': ?SellerCustomerDetailView._write_deletedAt(instance.deletedAt),
  'subscriptions': ?instance.subscriptions?.map((e) => e.toJson()).toList(),
  'bills': ?instance.bills?.map((e) => e.toJson()).toList(),
};
