// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_payment_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppPaymentView _$AppPaymentViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'billId',
      'method',
      'amount',
      'currency',
      'state',
      'failureKind',
      'failureReason',
      'attempt',
      'createdAt',
      'settledAt',
    ],
    disallowNullValues: const [
      'id',
      'billId',
      'method',
      'amount',
      'state',
      'attempt',
      'createdAt',
    ],
  );
  return AppPaymentView(
    id: json['id'] as String?,
    billId: json['billId'] as String?,
    method: AppPaymentView._read_method(json['method']),
    amount: AppPaymentView._read_amount(json['amount']),
    currency: json['currency'] as String?,
    state: AppPaymentView._read_state(json['state']),
    failureKind: AppPaymentView._read_failureKind(json['failureKind']),
    failureReason: json['failureReason'] as String?,
    attempt: AppPaymentView._read_attempt(json['attempt']),
    createdAt: AppPaymentView._read_createdAt(json['createdAt']),
    settledAt: AppPaymentView._read_settledAt(json['settledAt']),
  );
}

Map<String, dynamic> _$AppPaymentViewToJson(AppPaymentView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'billId': ?instance.billId,
      'method': ?AppPaymentView._write_method(instance.method),
      'amount': ?AppPaymentView._write_amount(instance.amount),
      'currency': ?instance.currency,
      'state': ?AppPaymentView._write_state(instance.state),
      'failureKind': ?AppPaymentView._write_failureKind(instance.failureKind),
      'failureReason': ?instance.failureReason,
      'attempt': ?AppPaymentView._write_attempt(instance.attempt),
      'createdAt': ?AppPaymentView._write_createdAt(instance.createdAt),
      'settledAt': ?AppPaymentView._write_settledAt(instance.settledAt),
    };
