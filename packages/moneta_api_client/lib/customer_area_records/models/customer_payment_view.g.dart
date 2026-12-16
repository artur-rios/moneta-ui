// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_payment_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPaymentView _$CustomerPaymentViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'method',
      'amount',
      'state',
      'failureKind',
      'cardBrand',
      'cardLast4',
      'createdAt',
      'settledAt',
      'refunds',
      'refundOption',
    ],
    disallowNullValues: const ['id', 'method', 'amount', 'state', 'createdAt'],
  );
  return CustomerPaymentView(
    id: json['id'] as String?,
    method: CustomerPaymentView._read_method(json['method']),
    amount: CustomerPaymentView._read_amount(json['amount']),
    state: CustomerPaymentView._read_state(json['state']),
    failureKind: CustomerPaymentView._read_failureKind(json['failureKind']),
    cardBrand: json['cardBrand'] as String?,
    cardLast4: json['cardLast4'] as String?,
    createdAt: CustomerPaymentView._read_createdAt(json['createdAt']),
    settledAt: CustomerPaymentView._read_settledAt(json['settledAt']),
    refunds: (json['refunds'] as List<dynamic>?)
        ?.map((e) => CustomerRefundView.fromJson(e as Map<String, dynamic>))
        .toList(),
    refundOption: CustomerPaymentView._read_refundOption(json['refundOption']),
  );
}

Map<String, dynamic> _$CustomerPaymentViewToJson(
  CustomerPaymentView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'method': ?CustomerPaymentView._write_method(instance.method),
  'amount': ?CustomerPaymentView._write_amount(instance.amount),
  'state': ?CustomerPaymentView._write_state(instance.state),
  'failureKind': ?CustomerPaymentView._write_failureKind(instance.failureKind),
  'cardBrand': ?instance.cardBrand,
  'cardLast4': ?instance.cardLast4,
  'createdAt': ?CustomerPaymentView._write_createdAt(instance.createdAt),
  'settledAt': ?CustomerPaymentView._write_settledAt(instance.settledAt),
  'refunds': ?instance.refunds?.map((e) => e.toJson()).toList(),
  'refundOption': ?CustomerPaymentView._write_refundOption(
    instance.refundOption,
  ),
};
