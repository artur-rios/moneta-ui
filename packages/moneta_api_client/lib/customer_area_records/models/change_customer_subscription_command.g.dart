// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_customer_subscription_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeCustomerSubscriptionCommand _$ChangeCustomerSubscriptionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['priceId', 'quantity']);
  return ChangeCustomerSubscriptionCommand(
    priceId: json['priceId'] as String?,
    quantity: ChangeCustomerSubscriptionCommand._read_quantity(
      json['quantity'],
    ),
  );
}

Map<String, dynamic> _$ChangeCustomerSubscriptionCommandToJson(
  ChangeCustomerSubscriptionCommand instance,
) => <String, dynamic>{
  'priceId': ?instance.priceId,
  'quantity': ?ChangeCustomerSubscriptionCommand._write_quantity(
    instance.quantity,
  ),
};
