// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_payment_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefundPaymentCommand _$RefundPaymentCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['amount']);
  return RefundPaymentCommand(
    amount: RefundPaymentCommand._read_amount(json['amount']),
  );
}

Map<String, dynamic> _$RefundPaymentCommandToJson(
  RefundPaymentCommand instance,
) => <String, dynamic>{
  'amount': ?RefundPaymentCommand._write_amount(instance.amount),
};
