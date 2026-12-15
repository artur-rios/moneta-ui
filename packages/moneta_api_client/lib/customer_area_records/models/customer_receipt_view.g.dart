// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_receipt_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerReceiptView _$CustomerReceiptViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'number', 'issuedAt', 'content'],
    disallowNullValues: const ['id', 'number', 'issuedAt', 'content'],
  );
  return CustomerReceiptView(
    id: json['id'] as String?,
    number: CustomerReceiptView._read_number(json['number']),
    issuedAt: CustomerReceiptView._read_issuedAt(json['issuedAt']),
    content: json['content'] == null
        ? null
        : ReceiptContent.fromJson(json['content'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$CustomerReceiptViewToJson(
  CustomerReceiptView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'number': ?CustomerReceiptView._write_number(instance.number),
  'issuedAt': ?CustomerReceiptView._write_issuedAt(instance.issuedAt),
  'content': ?instance.content?.toJson(),
};
