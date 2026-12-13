// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_order_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentOrderInput _$PaymentOrderInputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['method', 'currency', 'accounts'],
    disallowNullValues: const ['method'],
  );
  return PaymentOrderInput(
    method: PaymentOrderInput._read_method(json['method']),
    currency: json['currency'] as String?,
    accounts: (json['accounts'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
  );
}

Map<String, dynamic> _$PaymentOrderInputToJson(PaymentOrderInput instance) =>
    <String, dynamic>{
      'method': ?PaymentOrderInput._write_method(instance.method),
      'currency': ?instance.currency,
      'accounts': ?instance.accounts,
    };
