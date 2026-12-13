// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_seller_settings_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateSellerSettingsCommand _$UpdateSellerSettingsCommandFromJson(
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
    ],
  );
  return UpdateSellerSettingsCommand(
    name: json['name'] as String?,
    country: json['country'] as String?,
    taxNumber: json['taxNumber'] as String?,
    suspensionDays: UpdateSellerSettingsCommand._read_suspensionDays(
      json['suspensionDays'],
    ),
    retentionYears: UpdateSellerSettingsCommand._read_retentionYears(
      json['retentionYears'],
    ),
    customerCouponCodes: json['customerCouponCodes'] as bool?,
  );
}

Map<String, dynamic> _$UpdateSellerSettingsCommandToJson(
  UpdateSellerSettingsCommand instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'country': ?instance.country,
  'taxNumber': ?instance.taxNumber,
  'suspensionDays': ?UpdateSellerSettingsCommand._write_suspensionDays(
    instance.suspensionDays,
  ),
  'retentionYears': ?UpdateSellerSettingsCommand._write_retentionYears(
    instance.retentionYears,
  ),
  'customerCouponCodes': ?instance.customerCouponCodes,
};
