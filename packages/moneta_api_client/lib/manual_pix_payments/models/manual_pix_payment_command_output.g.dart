// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_pix_payment_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualPixPaymentCommandOutput _$ManualPixPaymentCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['payment'],
    requiredKeys: const ['payment'],
    disallowNullValues: const ['payment'],
  );
  return ManualPixPaymentCommandOutput(
    payment: ManualPixPaymentView.fromJson(
      json['payment'] as Map<String, dynamic>,
    ),
  );
}

Map<String, dynamic> _$ManualPixPaymentCommandOutputToJson(
  ManualPixPaymentCommandOutput instance,
) => <String, dynamic>{'payment': instance.payment.toJson()};
