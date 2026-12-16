// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberCommandOutput _$MemberCommandOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'identityId',
      'name',
      'email',
      'role',
      'joinedAt',
    ],
    disallowNullValues: const ['id', 'identityId', 'role', 'joinedAt'],
  );
  return MemberCommandOutput(
    id: json['id'] as String?,
    identityId: json['identityId'] as String?,
    name: json['name'] as String?,
    email: json['email'] as String?,
    role: MemberCommandOutput._read_role(json['role']),
    joinedAt: MemberCommandOutput._read_joinedAt(json['joinedAt']),
  );
}

Map<String, dynamic> _$MemberCommandOutputToJson(
  MemberCommandOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'identityId': ?instance.identityId,
  'name': ?instance.name,
  'email': ?instance.email,
  'role': ?MemberCommandOutput._write_role(instance.role),
  'joinedAt': ?MemberCommandOutput._write_joinedAt(instance.joinedAt),
};
