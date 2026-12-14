// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_bill_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppBillLine _$AppBillLineFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['description', 'quantity', 'amount'],
    disallowNullValues: const ['quantity', 'amount'],
  );
  return AppBillLine(
    description: json['description'] as String?,
    quantity: AppBillLine._read_quantity(json['quantity']),
    amount: AppBillLine._read_amount(json['amount']),
  );
}

Map<String, dynamic> _$AppBillLineToJson(AppBillLine instance) =>
    <String, dynamic>{
      'description': ?instance.description,
      'quantity': ?AppBillLine._write_quantity(instance.quantity),
      'amount': ?AppBillLine._write_amount(instance.amount),
    };
