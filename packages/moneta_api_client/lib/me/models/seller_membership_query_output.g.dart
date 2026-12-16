// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_membership_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerMembershipQueryOutput _$SellerMembershipQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['sellerId', 'name', 'country', 'state', 'role'],
    disallowNullValues: const ['sellerId', 'state', 'role'],
  );
  return SellerMembershipQueryOutput(
    sellerId: json['sellerId'] as String?,
    name: json['name'] as String?,
    country: json['country'] as String?,
    state: SellerMembershipQueryOutput._read_state(json['state']),
    role: SellerMembershipQueryOutput._read_role(json['role']),
  );
}

Map<String, dynamic> _$SellerMembershipQueryOutputToJson(
  SellerMembershipQueryOutput instance,
) => <String, dynamic>{
  'sellerId': ?instance.sellerId,
  'name': ?instance.name,
  'country': ?instance.country,
  'state': ?SellerMembershipQueryOutput._write_state(instance.state),
  'role': ?SellerMembershipQueryOutput._write_role(instance.role),
};
