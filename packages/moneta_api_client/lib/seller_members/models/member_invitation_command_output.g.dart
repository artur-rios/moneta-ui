// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_invitation_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberInvitationCommandOutput _$MemberInvitationCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'role',
      'state',
      'heimdallResult',
      'emailState',
      'createdAt',
      'expiresAt',
    ],
    disallowNullValues: const [
      'id',
      'role',
      'state',
      'heimdallResult',
      'createdAt',
      'expiresAt',
    ],
  );
  return MemberInvitationCommandOutput(
    id: json['id'] as String?,
    email: json['email'] as String?,
    role: MemberInvitationCommandOutput._read_role(json['role']),
    state: MemberInvitationCommandOutput._read_state(json['state']),
    heimdallResult: MemberInvitationCommandOutput._read_heimdallResult(
      json['heimdallResult'],
    ),
    emailState: MemberInvitationCommandOutput._read_emailState(
      json['emailState'],
    ),
    createdAt: MemberInvitationCommandOutput._read_createdAt(json['createdAt']),
    expiresAt: MemberInvitationCommandOutput._read_expiresAt(json['expiresAt']),
  );
}

Map<String, dynamic> _$MemberInvitationCommandOutputToJson(
  MemberInvitationCommandOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?instance.email,
  'role': ?MemberInvitationCommandOutput._write_role(instance.role),
  'state': ?MemberInvitationCommandOutput._write_state(instance.state),
  'heimdallResult': ?MemberInvitationCommandOutput._write_heimdallResult(
    instance.heimdallResult,
  ),
  'emailState': ?MemberInvitationCommandOutput._write_emailState(
    instance.emailState,
  ),
  'createdAt': ?MemberInvitationCommandOutput._write_createdAt(
    instance.createdAt,
  ),
  'expiresAt': ?MemberInvitationCommandOutput._write_expiresAt(
    instance.expiresAt,
  ),
};
