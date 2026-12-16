// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_payment_orders_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangePaymentOrdersCommand _$ChangePaymentOrdersCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['orders']);
  return ChangePaymentOrdersCommand(
    orders: (json['orders'] as List<dynamic>?)
        ?.map((e) => PaymentOrderInput.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$ChangePaymentOrdersCommandToJson(
  ChangePaymentOrdersCommand instance,
) => <String, dynamic>{
  'orders': ?instance.orders?.map((e) => e.toJson()).toList(),
};
