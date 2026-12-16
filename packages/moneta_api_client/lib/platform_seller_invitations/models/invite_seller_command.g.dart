// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_seller_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteSellerCommand _$InviteSellerCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['email']);
  return InviteSellerCommand(email: json['email'] as String?);
}

Map<String, dynamic> _$InviteSellerCommandToJson(
  InviteSellerCommand instance,
) => <String, dynamic>{'email': ?instance.email};
