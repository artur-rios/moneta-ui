// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationCommandOutput _$NotificationCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['applied'],
    disallowNullValues: const ['applied'],
  );
  return NotificationCommandOutput(applied: json['applied'] as bool?);
}

Map<String, dynamic> _$NotificationCommandOutputToJson(
  NotificationCommandOutput instance,
) => <String, dynamic>{'applied': ?instance.applied};
