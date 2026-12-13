// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_settings_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerSettingsCommandOutput _$SellerSettingsCommandOutputFromJson(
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
  return SellerSettingsCommandOutput(
    name: json['name'] as String?,
    country: json['country'] as String?,
    taxNumber: json['taxNumber'] as String?,
    suspensionDays: SellerSettingsCommandOutput._read_suspensionDays(
      json['suspensionDays'],
    ),
    retentionYears: SellerSettingsCommandOutput._read_retentionYears(
      json['retentionYears'],
    ),
    customerCouponCodes: json['customerCouponCodes'] as bool?,
    invoicesOn: json['invoicesOn'] as bool?,
  );
}

Map<String, dynamic> _$SellerSettingsCommandOutputToJson(
  SellerSettingsCommandOutput instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'country': ?instance.country,
  'taxNumber': ?instance.taxNumber,
  'suspensionDays': ?SellerSettingsCommandOutput._write_suspensionDays(
    instance.suspensionDays,
  ),
  'retentionYears': ?SellerSettingsCommandOutput._write_retentionYears(
    instance.retentionYears,
  ),
  'customerCouponCodes': ?instance.customerCouponCodes,
  'invoicesOn': ?instance.invoicesOn,
};
