// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_settings_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerSettingsQueryOutput _$SellerSettingsQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'name',
      'country',
      'taxNumber',
      'suspensionDays',
      'retentionYears',
      'customerCouponCodes',
      'invoicesOn',
    ],
    disallowNullValues: const [
      'suspensionDays',
      'retentionYears',
      'customerCouponCodes',
      'invoicesOn',
    ],
  );
  return SellerSettingsQueryOutput(
    name: json['name'] as String?,
    country: json['country'] as String?,
    taxNumber: json['taxNumber'] as String?,
    suspensionDays: SellerSettingsQueryOutput._read_suspensionDays(
      json['suspensionDays'],
    ),
    retentionYears: SellerSettingsQueryOutput._read_retentionYears(
      json['retentionYears'],
    ),
    customerCouponCodes: json['customerCouponCodes'] as bool?,
    invoicesOn: json['invoicesOn'] as bool?,
  );
}

Map<String, dynamic> _$SellerSettingsQueryOutputToJson(
  SellerSettingsQueryOutput instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'country': ?instance.country,
  'taxNumber': ?instance.taxNumber,
  'suspensionDays': ?SellerSettingsQueryOutput._write_suspensionDays(
    instance.suspensionDays,
  ),
  'retentionYears': ?SellerSettingsQueryOutput._write_retentionYears(
    instance.retentionYears,
  ),
  'customerCouponCodes': ?instance.customerCouponCodes,
  'invoicesOn': ?instance.invoicesOn,
};
