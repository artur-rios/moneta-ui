// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeHistory _$ChangeHistoryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['entries', 'more'],
    disallowNullValues: const ['more'],
  );
  return ChangeHistory(
    entries: (json['entries'] as List<dynamic>?)
        ?.map((e) => ChangeHistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
    more: json['more'] as bool?,
  );
}

Map<String, dynamic> _$ChangeHistoryToJson(ChangeHistory instance) =>
    <String, dynamic>{
      'entries': ?instance.entries?.map((e) => e.toJson()).toList(),
      'more': ?instance.more,
    };
