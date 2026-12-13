// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberQueryOutput _$MemberQueryOutputFromJson(Map<String, dynamic> json) {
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
  return MemberQueryOutput(
    id: json['id'] as String?,
    identityId: json['identityId'] as String?,
    name: json['name'] as String?,
    email: json['email'] as String?,
    role: MemberQueryOutput._read_role(json['role']),
    joinedAt: MemberQueryOutput._read_joinedAt(json['joinedAt']),
  );
}

Map<String, dynamic> _$MemberQueryOutputToJson(MemberQueryOutput instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'identityId': ?instance.identityId,
      'name': ?instance.name,
      'email': ?instance.email,
      'role': ?MemberQueryOutput._write_role(instance.role),
      'joinedAt': ?MemberQueryOutput._write_joinedAt(instance.joinedAt),
    };
