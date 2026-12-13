// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_key_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiKeyView _$ApiKeyViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'prefix', 'createdAt', 'lastUsedAt', 'revokedAt'],
    disallowNullValues: const ['id', 'createdAt'],
  );
  return ApiKeyView(
    id: json['id'] as String?,
    prefix: json['prefix'] as String?,
    createdAt: ApiKeyView._read_createdAt(json['createdAt']),
    lastUsedAt: ApiKeyView._read_lastUsedAt(json['lastUsedAt']),
    revokedAt: ApiKeyView._read_revokedAt(json['revokedAt']),
  );
}

Map<String, dynamic> _$ApiKeyViewToJson(ApiKeyView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'prefix': ?instance.prefix,
      'createdAt': ?ApiKeyView._write_createdAt(instance.createdAt),
      'lastUsedAt': ?ApiKeyView._write_lastUsedAt(instance.lastUsedAt),
      'revokedAt': ?ApiKeyView._write_revokedAt(instance.revokedAt),
    };
