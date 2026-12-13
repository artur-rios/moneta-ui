// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_membership_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerMembershipCommandOutput _$SellerMembershipCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['sellerId', 'name', 'country', 'state', 'role'],
    disallowNullValues: const ['sellerId', 'state', 'role'],
  );
  return SellerMembershipCommandOutput(
    sellerId: json['sellerId'] as String?,
    name: json['name'] as String?,
    country: json['country'] as String?,
    state: SellerMembershipCommandOutput._read_state(json['state']),
    role: SellerMembershipCommandOutput._read_role(json['role']),
  );
}

Map<String, dynamic> _$SellerMembershipCommandOutputToJson(
  SellerMembershipCommandOutput instance,
) => <String, dynamic>{
  'sellerId': ?instance.sellerId,
  'name': ?instance.name,
  'country': ?instance.country,
  'state': ?SellerMembershipCommandOutput._write_state(instance.state),
  'role': ?SellerMembershipCommandOutput._write_role(instance.role),
};
