// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_app_subscription_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CancelAppSubscriptionCommand _$CancelAppSubscriptionCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['timing'],
    disallowNullValues: const ['timing'],
  );
  return CancelAppSubscriptionCommand(
    timing: CancelAppSubscriptionCommand._read_timing(json['timing']),
  );
}

Map<String, dynamic> _$CancelAppSubscriptionCommandToJson(
  CancelAppSubscriptionCommand instance,
) => <String, dynamic>{
  'timing': ?CancelAppSubscriptionCommand._write_timing(instance.timing),
};
