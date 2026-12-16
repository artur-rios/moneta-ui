// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_invitation_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerInvitationCommandOutput _$SellerInvitationCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'state',
      'heimdallResult',
      'emailState',
      'createdAt',
      'expiresAt',
    ],
    disallowNullValues: const [
      'id',
      'state',
      'heimdallResult',
      'createdAt',
      'expiresAt',
    ],
  );
  return SellerInvitationCommandOutput(
    id: json['id'] as String?,
    email: json['email'] as String?,
    state: SellerInvitationCommandOutput._read_state(json['state']),
    heimdallResult: SellerInvitationCommandOutput._read_heimdallResult(
      json['heimdallResult'],
    ),
    emailState: SellerInvitationCommandOutput._read_emailState(
      json['emailState'],
    ),
    createdAt: SellerInvitationCommandOutput._read_createdAt(json['createdAt']),
    expiresAt: SellerInvitationCommandOutput._read_expiresAt(json['expiresAt']),
  );
}

Map<String, dynamic> _$SellerInvitationCommandOutputToJson(
  SellerInvitationCommandOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?instance.email,
  'state': ?SellerInvitationCommandOutput._write_state(instance.state),
  'heimdallResult': ?SellerInvitationCommandOutput._write_heimdallResult(
    instance.heimdallResult,
  ),
  'emailState': ?SellerInvitationCommandOutput._write_emailState(
    instance.emailState,
  ),
  'createdAt': ?SellerInvitationCommandOutput._write_createdAt(
    instance.createdAt,
  ),
  'expiresAt': ?SellerInvitationCommandOutput._write_expiresAt(
    instance.expiresAt,
  ),
};
