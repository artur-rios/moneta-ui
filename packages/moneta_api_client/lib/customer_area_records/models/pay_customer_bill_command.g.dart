// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_customer_bill_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayCustomerBillCommand _$PayCustomerBillCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['methodId'],
    disallowNullValues: const ['methodId'],
  );
  return PayCustomerBillCommand(methodId: json['methodId'] as String?);
}

Map<String, dynamic> _$PayCustomerBillCommandToJson(
  PayCustomerBillCommand instance,
) => <String, dynamic>{'methodId': ?instance.methodId};
