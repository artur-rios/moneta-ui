// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_export.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerExport _$CustomerExportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'exportedAt',
      'seller',
      'customer',
      'subscriptions',
      'bills',
      'payments',
      'refunds',
      'receipts',
      'paymentMethods',
    ],
    disallowNullValues: const ['exportedAt', 'customer'],
  );
  return CustomerExport(
    exportedAt: CustomerExport._read_exportedAt(json['exportedAt']),
    seller: json['seller'] as String?,
    customer: json['customer'] == null
        ? null
        : ExportedCustomer.fromJson(json['customer'] as Map<String, dynamic>),
    subscriptions: (json['subscriptions'] as List<dynamic>?)
        ?.map((e) => AppSubscriptionView.fromJson(e as Map<String, dynamic>))
        .toList(),
    bills: (json['bills'] as List<dynamic>?)
        ?.map((e) => AppBillView.fromJson(e as Map<String, dynamic>))
        .toList(),
    payments: (json['payments'] as List<dynamic>?)
        ?.map((e) => AppPaymentView.fromJson(e as Map<String, dynamic>))
        .toList(),
    refunds: (json['refunds'] as List<dynamic>?)
        ?.map((e) => AppRefundView.fromJson(e as Map<String, dynamic>))
        .toList(),
    receipts: (json['receipts'] as List<dynamic>?)
        ?.map((e) => ExportedReceipt.fromJson(e as Map<String, dynamic>))
        .toList(),
    paymentMethods: (json['paymentMethods'] as List<dynamic>?)
        ?.map((e) => CustomerMethodView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$CustomerExportToJson(
  CustomerExport instance,
) => <String, dynamic>{
  'exportedAt': ?CustomerExport._write_exportedAt(instance.exportedAt),
  'seller': ?instance.seller,
  'customer': ?instance.customer?.toJson(),
  'subscriptions': ?instance.subscriptions?.map((e) => e.toJson()).toList(),
  'bills': ?instance.bills?.map((e) => e.toJson()).toList(),
  'payments': ?instance.payments?.map((e) => e.toJson()).toList(),
  'refunds': ?instance.refunds?.map((e) => e.toJson()).toList(),
  'receipts': ?instance.receipts?.map((e) => e.toJson()).toList(),
  'paymentMethods': ?instance.paymentMethods?.map((e) => e.toJson()).toList(),
};
