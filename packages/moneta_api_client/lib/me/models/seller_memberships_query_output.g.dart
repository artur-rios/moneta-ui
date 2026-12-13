// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_memberships_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerMembershipsQueryOutput _$SellerMembershipsQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['sellers']);
  return SellerMembershipsQueryOutput(
    sellers: (json['sellers'] as List<dynamic>?)
        ?.map(
          (e) =>
              SellerMembershipQueryOutput.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic> _$SellerMembershipsQueryOutputToJson(
  SellerMembershipsQueryOutput instance,
) => <String, dynamic>{
  'sellers': ?instance.sellers?.map((e) => e.toJson()).toList(),
};
