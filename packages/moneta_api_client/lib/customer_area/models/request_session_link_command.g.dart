// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_session_link_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestSessionLinkCommand _$RequestSessionLinkCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['email']);
  return RequestSessionLinkCommand(email: json['email'] as String?);
}

Map<String, dynamic> _$RequestSessionLinkCommandToJson(
  RequestSessionLinkCommand instance,
) => <String, dynamic>{'email': ?instance.email};
