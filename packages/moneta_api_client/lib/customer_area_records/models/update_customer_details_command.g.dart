// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_customer_details_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCustomerDetailsCommand _$UpdateCustomerDetailsCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['name', 'billingCountry', 'taxNumber']);
  return UpdateCustomerDetailsCommand(
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    taxNumber: json['taxNumber'] as String?,
  );
}

Map<String, dynamic> _$UpdateCustomerDetailsCommandToJson(
  UpdateCustomerDetailsCommand instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'billingCountry': ?instance.billingCountry,
  'taxNumber': ?instance.taxNumber,
};
