// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_page_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutPageCommandOutput _$CheckoutPageCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['checkout', 'cardEntry', 'customerAction'],
    disallowNullValues: const ['checkout'],
  );
  return CheckoutPageCommandOutput(
    checkout: json['checkout'] == null
        ? null
        : CheckoutPageView.fromJson(json['checkout'] as Map<String, dynamic>),
    cardEntry: json['cardEntry'] == null
        ? null
        : CardEntryView.fromJson(json['cardEntry'] as Map<String, dynamic>),
    customerAction: json['customerAction'] as String?,
  );
}

Map<String, dynamic> _$CheckoutPageCommandOutputToJson(
  CheckoutPageCommandOutput instance,
) => <String, dynamic>{
  'checkout': ?instance.checkout?.toJson(),
  'cardEntry': ?instance.cardEntry?.toJson(),
  'customerAction': ?instance.customerAction,
};
