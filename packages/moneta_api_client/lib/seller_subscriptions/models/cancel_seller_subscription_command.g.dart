// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_seller_subscription_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CancelSellerSubscriptionCommand _$CancelSellerSubscriptionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['timing'],
    disallowNullValues: const ['timing'],
  );
  return CancelSellerSubscriptionCommand(
    timing: CancelSellerSubscriptionCommand._read_timing(json['timing']),
  );
}

Map<String, dynamic> _$CancelSellerSubscriptionCommandToJson(
  CancelSellerSubscriptionCommand instance,
) => <String, dynamic>{
  'timing': ?CancelSellerSubscriptionCommand._write_timing(instance.timing),
};
