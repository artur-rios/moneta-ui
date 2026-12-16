// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_dispute_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerDisputeView _$SellerDisputeViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'paymentId',
      'billId',
      'customerEmail',
      'customerName',
      'amount',
      'currency',
      'reason',
      'answerBy',
      'state',
      'companyUrl',
      'openedAt',
      'closedAt',
    ],
    disallowNullValues: const [
      'id',
      'paymentId',
      'billId',
      'amount',
      'state',
      'openedAt',
    ],
  );
  return SellerDisputeView(
    id: json['id'] as String?,
    paymentId: json['paymentId'] as String?,
    billId: json['billId'] as String?,
    customerEmail: json['customerEmail'] as String?,
    customerName: json['customerName'] as String?,
    amount: SellerDisputeView._read_amount(json['amount']),
    currency: json['currency'] as String?,
    reason: json['reason'] as String?,
    answerBy: SellerDisputeView._read_answerBy(json['answerBy']),
    state: SellerDisputeView._read_state(json['state']),
    companyUrl: json['companyUrl'] as String?,
    openedAt: SellerDisputeView._read_openedAt(json['openedAt']),
    closedAt: SellerDisputeView._read_closedAt(json['closedAt']),
  );
}

Map<String, dynamic> _$SellerDisputeViewToJson(SellerDisputeView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'paymentId': ?instance.paymentId,
      'billId': ?instance.billId,
      'customerEmail': ?instance.customerEmail,
      'customerName': ?instance.customerName,
      'amount': ?SellerDisputeView._write_amount(instance.amount),
      'currency': ?instance.currency,
      'reason': ?instance.reason,
      'answerBy': ?SellerDisputeView._write_answerBy(instance.answerBy),
      'state': ?SellerDisputeView._write_state(instance.state),
      'companyUrl': ?instance.companyUrl,
      'openedAt': ?SellerDisputeView._write_openedAt(instance.openedAt),
      'closedAt': ?SellerDisputeView._write_closedAt(instance.closedAt),
    };
