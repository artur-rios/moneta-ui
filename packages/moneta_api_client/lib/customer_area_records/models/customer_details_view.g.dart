// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_details_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerDetailsView _$CustomerDetailsViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'email', 'billingCountry', 'taxNumber'],
  );
  return CustomerDetailsView(
    name: json['name'] as String?,
    email: json['email'] as String?,
    billingCountry: json['billingCountry'] as String?,
    taxNumber: json['taxNumber'] as String?,
  );
}

Map<String, dynamic> _$CustomerDetailsViewToJson(
  CustomerDetailsView instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'email': ?instance.email,
  'billingCountry': ?instance.billingCountry,
  'taxNumber': ?instance.taxNumber,
};
