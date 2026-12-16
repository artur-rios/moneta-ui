// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_page_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutPageQueryOutput _$CheckoutPageQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['checkout'],
    disallowNullValues: const ['checkout'],
  );
  return CheckoutPageQueryOutput(
    checkout: json['checkout'] == null
        ? null
        : CheckoutPageView.fromJson(json['checkout'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$CheckoutPageQueryOutputToJson(
  CheckoutPageQueryOutput instance,
) => <String, dynamic>{'checkout': ?instance.checkout?.toJson()};
