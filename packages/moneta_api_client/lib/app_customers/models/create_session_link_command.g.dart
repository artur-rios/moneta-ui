// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_session_link_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateSessionLinkCommand _$CreateSessionLinkCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['returnUrl']);
  return CreateSessionLinkCommand(returnUrl: json['returnUrl'] as String?);
}

Map<String, dynamic> _$CreateSessionLinkCommandToJson(
  CreateSessionLinkCommand instance,
) => <String, dynamic>{'returnUrl': ?instance.returnUrl};
