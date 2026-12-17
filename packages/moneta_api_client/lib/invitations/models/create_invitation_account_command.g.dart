// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_invitation_account_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateInvitationAccountCommand _$CreateInvitationAccountCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['name', 'password']);
  return CreateInvitationAccountCommand(
    name: json['name'] as String?,
    password: json['password'] as String?,
  );
}

Map<String, dynamic> _$CreateInvitationAccountCommandToJson(
  CreateInvitationAccountCommand instance,
) => <String, dynamic>{'name': ?instance.name, 'password': ?instance.password};
