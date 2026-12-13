// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_invitation_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberInvitationQueryOutput _$MemberInvitationQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'role',
      'heimdallResult',
      'emailState',
      'createdAt',
      'expiresAt',
    ],
    disallowNullValues: const [
      'id',
      'role',
      'heimdallResult',
      'createdAt',
      'expiresAt',
    ],
  );
  return MemberInvitationQueryOutput(
    id: json['id'] as String?,
    email: json['email'] as String?,
    role: MemberInvitationQueryOutput._read_role(json['role']),
    heimdallResult: MemberInvitationQueryOutput._read_heimdallResult(
      json['heimdallResult'],
    ),
    emailState: MemberInvitationQueryOutput._read_emailState(
      json['emailState'],
    ),
    createdAt: MemberInvitationQueryOutput._read_createdAt(json['createdAt']),
    expiresAt: MemberInvitationQueryOutput._read_expiresAt(json['expiresAt']),
  );
}

Map<String, dynamic> _$MemberInvitationQueryOutputToJson(
  MemberInvitationQueryOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?instance.email,
  'role': ?MemberInvitationQueryOutput._write_role(instance.role),
  'heimdallResult': ?MemberInvitationQueryOutput._write_heimdallResult(
    instance.heimdallResult,
  ),
  'emailState': ?MemberInvitationQueryOutput._write_emailState(
    instance.emailState,
  ),
  'createdAt': ?MemberInvitationQueryOutput._write_createdAt(
    instance.createdAt,
  ),
  'expiresAt': ?MemberInvitationQueryOutput._write_expiresAt(
    instance.expiresAt,
  ),
};
