// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_seller_invitation_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcceptSellerInvitationCommand _$AcceptSellerInvitationCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['name', 'country']);
  return AcceptSellerInvitationCommand(
    name: json['name'] as String?,
    country: json['country'] as String?,
  );
}

Map<String, dynamic> _$AcceptSellerInvitationCommandToJson(
  AcceptSellerInvitationCommand instance,
) => <String, dynamic>{'name': ?instance.name, 'country': ?instance.country};
