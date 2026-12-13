// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_orders_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentOrdersCommandOutput _$PaymentOrdersCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['orders']);
  return PaymentOrdersCommandOutput(
    orders: (json['orders'] as List<dynamic>?)
        ?.map((e) => PaymentOrderView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$PaymentOrdersCommandOutputToJson(
  PaymentOrdersCommandOutput instance,
) => <String, dynamic>{
  'orders': ?instance.orders?.map((e) => e.toJson()).toList(),
};
