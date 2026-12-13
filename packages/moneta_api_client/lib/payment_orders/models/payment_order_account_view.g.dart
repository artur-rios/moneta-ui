// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_order_account_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentOrderAccountView _$PaymentOrderAccountViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'company'],
    disallowNullValues: const ['id'],
  );
  return PaymentOrderAccountView(
    id: json['id'] as String?,
    company: json['company'] as String?,
  );
}

Map<String, dynamic> _$PaymentOrderAccountViewToJson(
  PaymentOrderAccountView instance,
) => <String, dynamic>{'id': ?instance.id, 'company': ?instance.company};
