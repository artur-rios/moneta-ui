// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_disputes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerDisputes _$SellerDisputesFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['disputes', 'more'],
    disallowNullValues: const ['more'],
  );
  return SellerDisputes(
    disputes: (json['disputes'] as List<dynamic>?)
        ?.map((e) => SellerDisputeView.fromJson(e as Map<String, dynamic>))
        .toList(),
    more: json['more'] as bool?,
  );
}

Map<String, dynamic> _$SellerDisputesToJson(SellerDisputes instance) =>
    <String, dynamic>{
      'disputes': ?instance.disputes?.map((e) => e.toJson()).toList(),
      'more': ?instance.more,
    };
