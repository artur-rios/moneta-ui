// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_history_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeHistoryEntry _$ChangeHistoryEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'at',
      'actor',
      'actorName',
      'actorEmail',
      'recordKind',
      'recordId',
      'before',
      'after',
    ],
    disallowNullValues: const ['at', 'actor', 'recordKind', 'recordId'],
  );
  return ChangeHistoryEntry(
    at: ChangeHistoryEntry._read_at(json['at']),
    actor: json['actor'] as String?,
    actorName: json['actorName'] as String?,
    actorEmail: json['actorEmail'] as String?,
    recordKind: ChangeHistoryEntry._read_recordKind(json['recordKind']),
    recordId: json['recordId'] as String?,
    before: json['before'] as String?,
    after: json['after'] as String?,
  );
}

Map<String, dynamic> _$ChangeHistoryEntryToJson(ChangeHistoryEntry instance) =>
    <String, dynamic>{
      'at': ?ChangeHistoryEntry._write_at(instance.at),
      'actor': ?instance.actor,
      'actorName': ?instance.actorName,
      'actorEmail': ?instance.actorEmail,
      'recordKind': ?ChangeHistoryEntry._write_recordKind(instance.recordKind),
      'recordId': ?instance.recordId,
      'before': ?instance.before,
      'after': ?instance.after,
    };
