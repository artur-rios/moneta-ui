// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_member_role_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangeMemberRoleCommand _$ChangeMemberRoleCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['role']);
  return ChangeMemberRoleCommand(role: json['role'] as String?);
}

Map<String, dynamic> _$ChangeMemberRoleCommandToJson(
  ChangeMemberRoleCommand instance,
) => <String, dynamic>{'role': ?instance.role};
