// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiptLine _$ReceiptLineFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['description', 'quantity', 'amount'],
    disallowNullValues: const ['quantity', 'amount'],
  );
  return ReceiptLine(
    description: json['description'] as String?,
    quantity: ReceiptLine._read_quantity(json['quantity']),
    amount: ReceiptLine._read_amount(json['amount']),
  );
}

Map<String, dynamic> _$ReceiptLineToJson(ReceiptLine instance) =>
    <String, dynamic>{
      'description': ?instance.description,
      'quantity': ?ReceiptLine._write_quantity(instance.quantity),
      'amount': ?ReceiptLine._write_amount(instance.amount),
    };
