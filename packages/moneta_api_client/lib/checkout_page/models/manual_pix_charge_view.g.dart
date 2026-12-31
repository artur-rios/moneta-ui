// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_pix_charge_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualPixChargeView _$ManualPixChargeViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['code', 'reference', 'amount'],
    disallowNullValues: const ['amount'],
  );
  return ManualPixChargeView(
    code: json['code'] as String?,
    reference: json['reference'] as String?,
    amount: ManualPixChargeView._read_amount(json['amount']),
  );
}

Map<String, dynamic> _$ManualPixChargeViewToJson(
  ManualPixChargeView instance,
) => <String, dynamic>{
  'code': ?instance.code,
  'reference': ?instance.reference,
  'amount': ?ManualPixChargeView._write_amount(instance.amount),
};
