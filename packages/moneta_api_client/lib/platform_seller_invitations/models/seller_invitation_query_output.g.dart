// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_invitation_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerInvitationQueryOutput _$SellerInvitationQueryOutputFromJson(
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
      'acceptedAt',
      'revokedAt',
    ],
    disallowNullValues: const [
      'id',
      'state',
      'heimdallResult',
      'createdAt',
      'expiresAt',
    ],
  );
  return SellerInvitationQueryOutput(
    id: json['id'] as String?,
    email: json['email'] as String?,
    state: SellerInvitationQueryOutput._read_state(json['state']),
    heimdallResult: SellerInvitationQueryOutput._read_heimdallResult(
      json['heimdallResult'],
    ),
    emailState: SellerInvitationQueryOutput._read_emailState(
      json['emailState'],
    ),
    createdAt: SellerInvitationQueryOutput._read_createdAt(json['createdAt']),
    expiresAt: SellerInvitationQueryOutput._read_expiresAt(json['expiresAt']),
    acceptedAt: SellerInvitationQueryOutput._read_acceptedAt(
      json['acceptedAt'],
    ),
    revokedAt: SellerInvitationQueryOutput._read_revokedAt(json['revokedAt']),
  );
}

Map<String, dynamic> _$SellerInvitationQueryOutputToJson(
  SellerInvitationQueryOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?instance.email,
  'state': ?SellerInvitationQueryOutput._write_state(instance.state),
  'heimdallResult': ?SellerInvitationQueryOutput._write_heimdallResult(
    instance.heimdallResult,
  ),
  'emailState': ?SellerInvitationQueryOutput._write_emailState(
    instance.emailState,
  ),
  'createdAt': ?SellerInvitationQueryOutput._write_createdAt(
    instance.createdAt,
  ),
  'expiresAt': ?SellerInvitationQueryOutput._write_expiresAt(
    instance.expiresAt,
  ),
  'acceptedAt': ?SellerInvitationQueryOutput._write_acceptedAt(
    instance.acceptedAt,
  ),
  'revokedAt': ?SellerInvitationQueryOutput._write_revokedAt(
    instance.revokedAt,
  ),
};
