// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_receipt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedReceipt _$ExportedReceiptFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'number', 'issuedAt', 'content'],
    disallowNullValues: const ['id', 'number', 'issuedAt', 'content'],
  );
  return ExportedReceipt(
    id: json['id'] as String?,
    number: ExportedReceipt._read_number(json['number']),
    issuedAt: ExportedReceipt._read_issuedAt(json['issuedAt']),
    content: json['content'] == null
        ? null
        : ReceiptContent.fromJson(json['content'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$ExportedReceiptToJson(ExportedReceipt instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'number': ?ExportedReceipt._write_number(instance.number),
      'issuedAt': ?ExportedReceipt._write_issuedAt(instance.issuedAt),
      'content': ?instance.content?.toJson(),
    };
