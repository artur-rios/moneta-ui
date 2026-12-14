// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_session_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSessionView _$CustomerSessionViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'token',
      'customerId',
      'customerName',
      'customerEmail',
      'sellerId',
      'sellerName',
      'returnUrl',
    ],
    disallowNullValues: const ['customerId', 'sellerId'],
  );
  return CustomerSessionView(
    token: json['token'] as String?,
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    customerEmail: json['customerEmail'] as String?,
    sellerId: json['sellerId'] as String?,
    sellerName: json['sellerName'] as String?,
    returnUrl: json['returnUrl'] as String?,
  );
}

Map<String, dynamic> _$CustomerSessionViewToJson(
  CustomerSessionView instance,
) => <String, dynamic>{
  'token': ?instance.token,
  'customerId': ?instance.customerId,
  'customerName': ?instance.customerName,
  'customerEmail': ?instance.customerEmail,
  'sellerId': ?instance.sellerId,
  'sellerName': ?instance.sellerName,
  'returnUrl': ?instance.returnUrl,
};
