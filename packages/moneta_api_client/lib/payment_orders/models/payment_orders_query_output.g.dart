// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_orders_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentOrdersQueryOutput _$PaymentOrdersQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['orders']);
  return PaymentOrdersQueryOutput(
    orders: (json['orders'] as List<dynamic>?)
        ?.map((e) => PaymentOrderView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$PaymentOrdersQueryOutputToJson(
  PaymentOrdersQueryOutput instance,
) => <String, dynamic>{
  'orders': ?instance.orders?.map((e) => e.toJson()).toList(),
};
