// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_order_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentOrderView _$PaymentOrderViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['method', 'currency', 'accounts'],
    disallowNullValues: const ['method'],
  );
  return PaymentOrderView(
    method: PaymentOrderView._read_method(json['method']),
    currency: json['currency'] as String?,
    accounts: (json['accounts'] as List<dynamic>?)
        ?.map(
          (e) => PaymentOrderAccountView.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic> _$PaymentOrderViewToJson(PaymentOrderView instance) =>
    <String, dynamic>{
      'method': ?PaymentOrderView._write_method(instance.method),
      'currency': ?instance.currency,
      'accounts': ?instance.accounts?.map((e) => e.toJson()).toList(),
    };
