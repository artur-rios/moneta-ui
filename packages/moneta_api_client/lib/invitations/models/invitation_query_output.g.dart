// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitationQueryOutput _$InvitationQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['kind', 'email', 'expiresAt', 'sellerName', 'role'],
    disallowNullValues: const ['kind', 'expiresAt'],
  );
  return InvitationQueryOutput(
    kind: InvitationQueryOutput._read_kind(json['kind']),
    email: json['email'] as String?,
    expiresAt: InvitationQueryOutput._read_expiresAt(json['expiresAt']),
    sellerName: json['sellerName'] as String?,
    role: InvitationQueryOutput._read_role(json['role']),
  );
}

Map<String, dynamic> _$InvitationQueryOutputToJson(
  InvitationQueryOutput instance,
) => <String, dynamic>{
  'kind': ?InvitationQueryOutput._write_kind(instance.kind),
  'email': ?instance.email,
  'expiresAt': ?InvitationQueryOutput._write_expiresAt(instance.expiresAt),
  'sellerName': ?instance.sellerName,
  'role': ?InvitationQueryOutput._write_role(instance.role),
};
