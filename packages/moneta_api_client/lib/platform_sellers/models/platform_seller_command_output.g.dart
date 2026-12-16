// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_seller_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformSellerCommandOutput _$PlatformSellerCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'name', 'country', 'state', 'createdAt'],
    disallowNullValues: const ['id', 'state', 'createdAt'],
  );
  return PlatformSellerCommandOutput(
    id: json['id'] as String?,
    name: json['name'] as String?,
    country: json['country'] as String?,
    state: PlatformSellerCommandOutput._read_state(json['state']),
    createdAt: PlatformSellerCommandOutput._read_createdAt(json['createdAt']),
  );
}

Map<String, dynamic> _$PlatformSellerCommandOutputToJson(
  PlatformSellerCommandOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'country': ?instance.country,
  'state': ?PlatformSellerCommandOutput._write_state(instance.state),
  'createdAt': ?PlatformSellerCommandOutput._write_createdAt(
    instance.createdAt,
  ),
};
