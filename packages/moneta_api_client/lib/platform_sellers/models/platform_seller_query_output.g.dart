// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_seller_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformSellerQueryOutput _$PlatformSellerQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'name',
      'country',
      'state',
      'createdAt',
      'members',
    ],
    disallowNullValues: const ['id', 'state', 'createdAt', 'members'],
  );
  return PlatformSellerQueryOutput(
    id: json['id'] as String?,
    name: json['name'] as String?,
    country: json['country'] as String?,
    state: PlatformSellerQueryOutput._read_state(json['state']),
    createdAt: PlatformSellerQueryOutput._read_createdAt(json['createdAt']),
    members: PlatformSellerQueryOutput._read_members(json['members']),
  );
}

Map<String, dynamic> _$PlatformSellerQueryOutputToJson(
  PlatformSellerQueryOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'country': ?instance.country,
  'state': ?PlatformSellerQueryOutput._write_state(instance.state),
  'createdAt': ?PlatformSellerQueryOutput._write_createdAt(instance.createdAt),
  'members': ?PlatformSellerQueryOutput._write_members(instance.members),
};
