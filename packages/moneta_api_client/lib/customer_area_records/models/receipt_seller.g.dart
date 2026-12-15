// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_seller.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiptSeller _$ReceiptSellerFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['name', 'country', 'taxNumber']);
  return ReceiptSeller(
    name: json['name'] as String?,
    country: json['country'] as String?,
    taxNumber: json['taxNumber'] as String?,
  );
}

Map<String, dynamic> _$ReceiptSellerToJson(ReceiptSeller instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'country': ?instance.country,
      'taxNumber': ?instance.taxNumber,
    };
