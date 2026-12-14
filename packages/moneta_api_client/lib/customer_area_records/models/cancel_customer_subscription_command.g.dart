// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_customer_subscription_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CancelCustomerSubscriptionCommand _$CancelCustomerSubscriptionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['timing'],
    disallowNullValues: const ['timing'],
  );
  return CancelCustomerSubscriptionCommand(
    timing: CancelCustomerSubscriptionCommand._read_timing(json['timing']),
  );
}

Map<String, dynamic> _$CancelCustomerSubscriptionCommandToJson(
  CancelCustomerSubscriptionCommand instance,
) => <String, dynamic>{
  'timing': ?CancelCustomerSubscriptionCommand._write_timing(instance.timing),
};
