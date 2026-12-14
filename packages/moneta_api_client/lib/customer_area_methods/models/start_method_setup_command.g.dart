// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_method_setup_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartMethodSetupCommand _$StartMethodSetupCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['subscriptionId'],
    disallowNullValues: const ['subscriptionId'],
  );
  return StartMethodSetupCommand(
    subscriptionId: json['subscriptionId'] as String?,
  );
}

Map<String, dynamic> _$StartMethodSetupCommandToJson(
  StartMethodSetupCommand instance,
) => <String, dynamic>{'subscriptionId': ?instance.subscriptionId};
