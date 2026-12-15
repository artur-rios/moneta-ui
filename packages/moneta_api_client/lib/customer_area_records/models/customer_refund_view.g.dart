// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_refund_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerRefundView _$CustomerRefundViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'amount',
      'kind',
      'state',
      'createdAt',
      'settledAt',
    ],
    disallowNullValues: const ['id', 'amount', 'kind', 'state', 'createdAt'],
  );
  return CustomerRefundView(
    id: json['id'] as String?,
    amount: CustomerRefundView._read_amount(json['amount']),
    kind: CustomerRefundView._read_kind(json['kind']),
    state: CustomerRefundView._read_state(json['state']),
    createdAt: CustomerRefundView._read_createdAt(json['createdAt']),
    settledAt: CustomerRefundView._read_settledAt(json['settledAt']),
  );
}

Map<String, dynamic> _$CustomerRefundViewToJson(CustomerRefundView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'amount': ?CustomerRefundView._write_amount(instance.amount),
      'kind': ?CustomerRefundView._write_kind(instance.kind),
      'state': ?CustomerRefundView._write_state(instance.state),
      'createdAt': ?CustomerRefundView._write_createdAt(instance.createdAt),
      'settledAt': ?CustomerRefundView._write_settledAt(instance.settledAt),
    };
