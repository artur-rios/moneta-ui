// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_change_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionChangeCommandOutput _$SubscriptionChangeCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['subscription', 'bill']);
  return SubscriptionChangeCommandOutput(
    subscription: json['subscription'] == null
        ? null
        : AppSubscriptionView.fromJson(
            json['subscription'] as Map<String, dynamic>,
          ),
    bill: json['bill'] == null
        ? null
        : AppBillView.fromJson(json['bill'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$SubscriptionChangeCommandOutputToJson(
  SubscriptionChangeCommandOutput instance,
) => <String, dynamic>{
  'subscription': ?instance.subscription?.toJson(),
  'bill': ?instance.bill?.toJson(),
};
