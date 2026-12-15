// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiptPayment _$ReceiptPaymentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['method', 'cardBrand', 'cardLast4'],
    disallowNullValues: const ['method'],
  );
  return ReceiptPayment(
    method: ReceiptPayment._read_method(json['method']),
    cardBrand: json['cardBrand'] as String?,
    cardLast4: json['cardLast4'] as String?,
  );
}

Map<String, dynamic> _$ReceiptPaymentToJson(ReceiptPayment instance) =>
    <String, dynamic>{
      'method': ?ReceiptPayment._write_method(instance.method),
      'cardBrand': ?instance.cardBrand,
      'cardLast4': ?instance.cardLast4,
    };
