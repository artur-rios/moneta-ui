// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_app_subscription_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeAppSubscriptionCommand _$ChangeAppSubscriptionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['priceId', 'quantity']);
  return ChangeAppSubscriptionCommand(
    priceId: json['priceId'] as String?,
    quantity: ChangeAppSubscriptionCommand._read_quantity(json['quantity']),
  );
}

Map<String, dynamic> _$ChangeAppSubscriptionCommandToJson(
  ChangeAppSubscriptionCommand instance,
) => <String, dynamic>{
  'priceId': ?instance.priceId,
  'quantity': ?ChangeAppSubscriptionCommand._write_quantity(instance.quantity),
};
