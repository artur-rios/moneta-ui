// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_card_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveCardCommand _$SaveCardCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['setupId', 'entryToken'],
    disallowNullValues: const ['setupId'],
  );
  return SaveCardCommand(
    setupId: json['setupId'] as String?,
    entryToken: json['entryToken'] as String?,
  );
}

Map<String, dynamic> _$SaveCardCommandToJson(SaveCardCommand instance) =>
    <String, dynamic>{
      'setupId': ?instance.setupId,
      'entryToken': ?instance.entryToken,
    };
