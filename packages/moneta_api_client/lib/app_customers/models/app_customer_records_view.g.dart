// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_customer_records_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCustomerRecordsView _$AppCustomerRecordsViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'email',
      'name',
      'billingCountry',
      'reference',
      'deletedAt',
      'subscriptions',
      'bills',
      'payments',
    ],
    disallowNullValues: const ['id'],
  );
  return AppCustomerRecordsView(
    id: json['id'] as String?,
    email: json['email'] as String?,
    name: json['name'] as String?,
    billingCountry: json['billingCountry'] as String?,
    reference: json['reference'] as String?,
    deletedAt: AppCustomerRecordsView._read_deletedAt(json['deletedAt']),
    subscriptions: (json['subscriptions'] as List<dynamic>?)
        ?.map((e) => AppSubscriptionView.fromJson(e as Map<String, dynamic>))
        .toList(),
    bills: (json['bills'] as List<dynamic>?)
        ?.map((e) => AppBillView.fromJson(e as Map<String, dynamic>))
        .toList(),
    payments: (json['payments'] as List<dynamic>?)
        ?.map((e) => AppPaymentView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$AppCustomerRecordsViewToJson(
  AppCustomerRecordsView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'email': ?instance.email,
  'name': ?instance.name,
  'billingCountry': ?instance.billingCountry,
  'reference': ?instance.reference,
  'deletedAt': ?AppCustomerRecordsView._write_deletedAt(instance.deletedAt),
  'subscriptions': ?instance.subscriptions?.map((e) => e.toJson()).toList(),
  'bills': ?instance.bills?.map((e) => e.toJson()).toList(),
  'payments': ?instance.payments?.map((e) => e.toJson()).toList(),
};
