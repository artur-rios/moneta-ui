// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_content.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiptContent _$ReceiptContentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['seller', 'customer', 'bill', 'payment'],
    disallowNullValues: const ['seller', 'customer', 'bill'],
  );
  return ReceiptContent(
    seller: json['seller'] == null
        ? null
        : ReceiptSeller.fromJson(json['seller'] as Map<String, dynamic>),
    customer: json['customer'] == null
        ? null
        : ReceiptCustomer.fromJson(json['customer'] as Map<String, dynamic>),
    bill: json['bill'] == null
        ? null
        : ReceiptBill.fromJson(json['bill'] as Map<String, dynamic>),
    payment: json['payment'] == null
        ? null
        : ReceiptPayment.fromJson(json['payment'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$ReceiptContentToJson(ReceiptContent instance) =>
    <String, dynamic>{
      'seller': ?instance.seller?.toJson(),
      'customer': ?instance.customer?.toJson(),
      'bill': ?instance.bill?.toJson(),
      'payment': ?instance.payment?.toJson(),
    };
