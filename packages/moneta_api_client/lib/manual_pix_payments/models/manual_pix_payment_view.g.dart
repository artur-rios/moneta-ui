// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_pix_payment_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualPixPaymentView _$ManualPixPaymentViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'amount',
      'currency',
      'reference',
      'state',
      'createdAt',
      'settledAt',
      'customerId',
      'customerName',
      'customerEmail',
      'productName',
      'checkoutState',
      'checkoutExpiresAt',
      'returnOutsideMoneta',
    ],
    disallowNullValues: const [
      'id',
      'amount',
      'state',
      'createdAt',
      'customerId',
      'returnOutsideMoneta',
    ],
  );
  return ManualPixPaymentView(
    id: json['id'] as String?,
    amount: ManualPixPaymentView._read_amount(json['amount']),
    currency: json['currency'] as String?,
    reference: json['reference'] as String?,
    state: ManualPixPaymentView._read_state(json['state']),
    createdAt: ManualPixPaymentView._read_createdAt(json['createdAt']),
    settledAt: ManualPixPaymentView._read_settledAt(json['settledAt']),
    customerId: json['customerId'] as String?,
    customerName: json['customerName'] as String?,
    customerEmail: json['customerEmail'] as String?,
    productName: json['productName'] as String?,
    checkoutState: ManualPixPaymentView._read_checkoutState(
      json['checkoutState'],
    ),
    checkoutExpiresAt: ManualPixPaymentView._read_checkoutExpiresAt(
      json['checkoutExpiresAt'],
    ),
    returnOutsideMoneta: json['returnOutsideMoneta'] as bool?,
  );
}

Map<String, dynamic> _$ManualPixPaymentViewToJson(
  ManualPixPaymentView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'amount': ?ManualPixPaymentView._write_amount(instance.amount),
  'currency': ?instance.currency,
  'reference': ?instance.reference,
  'state': ?ManualPixPaymentView._write_state(instance.state),
  'createdAt': ?ManualPixPaymentView._write_createdAt(instance.createdAt),
  'settledAt': ?ManualPixPaymentView._write_settledAt(instance.settledAt),
  'customerId': ?instance.customerId,
  'customerName': ?instance.customerName,
  'customerEmail': ?instance.customerEmail,
  'productName': ?instance.productName,
  'checkoutState': ?ManualPixPaymentView._write_checkoutState(
    instance.checkoutState,
  ),
  'checkoutExpiresAt': ?ManualPixPaymentView._write_checkoutExpiresAt(
    instance.checkoutExpiresAt,
  ),
  'returnOutsideMoneta': ?instance.returnOutsideMoneta,
};
