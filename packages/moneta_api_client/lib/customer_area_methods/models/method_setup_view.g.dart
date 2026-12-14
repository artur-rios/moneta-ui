// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'method_setup_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MethodSetupView _$MethodSetupViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'subscriptionId', 'currency', 'method'],
    disallowNullValues: const ['id', 'subscriptionId'],
  );
  return MethodSetupView(
    id: json['id'] as String?,
    subscriptionId: json['subscriptionId'] as String?,
    currency: json['currency'] as String?,
    method: json['method'] == null
        ? null
        : CustomerMethodView.fromJson(json['method'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$MethodSetupViewToJson(MethodSetupView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'subscriptionId': ?instance.subscriptionId,
      'currency': ?instance.currency,
      'method': ?instance.method?.toJson(),
    };
