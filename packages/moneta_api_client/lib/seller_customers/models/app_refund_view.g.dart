// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_refund_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppRefundView _$AppRefundViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'paymentId',
      'amount',
      'currency',
      'kind',
      'state',
    ],
    disallowNullValues: const ['id', 'paymentId', 'amount', 'kind', 'state'],
  );
  return AppRefundView(
    id: json['id'] as String?,
    paymentId: json['paymentId'] as String?,
    amount: AppRefundView._read_amount(json['amount']),
    currency: json['currency'] as String?,
    kind: AppRefundView._read_kind(json['kind']),
    state: AppRefundView._read_state(json['state']),
  );
}

Map<String, dynamic> _$AppRefundViewToJson(AppRefundView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'paymentId': ?instance.paymentId,
      'amount': ?AppRefundView._write_amount(instance.amount),
      'currency': ?instance.currency,
      'kind': ?AppRefundView._write_kind(instance.kind),
      'state': ?AppRefundView._write_state(instance.state),
    };
