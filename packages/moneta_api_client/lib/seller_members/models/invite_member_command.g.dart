// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_member_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteMemberCommand _$InviteMemberCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['email', 'role']);
  return InviteMemberCommand(
    email: json['email'] as String?,
    role: json['role'] as String?,
  );
}

Map<String, dynamic> _$InviteMemberCommandToJson(
  InviteMemberCommand instance,
) => <String, dynamic>{'email': ?instance.email, 'role': ?instance.role};
