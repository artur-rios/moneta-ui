// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_account_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentAccountView _$PaymentAccountViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'company',
      'state',
      'methods',
      'currencies',
      'credentials',
      'notificationAddress',
      'connectedAt',
    ],
    disallowNullValues: const ['id', 'state', 'connectedAt'],
  );
  return PaymentAccountView(
    id: json['id'] as String?,
    company: json['company'] as String?,
    state: PaymentAccountView._read_state(json['state']),
    methods: PaymentAccountView._read_methods(json['methods']),
    currencies: (json['currencies'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    credentials: (json['credentials'] as List<dynamic>?)
        ?.map((e) => PaymentCredentialHint.fromJson(e as Map<String, dynamic>))
        .toList(),
    notificationAddress: json['notificationAddress'] as String?,
    connectedAt: PaymentAccountView._read_connectedAt(json['connectedAt']),
  );
}

Map<String, dynamic> _$PaymentAccountViewToJson(
  PaymentAccountView instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'company': ?instance.company,
  'state': ?PaymentAccountView._write_state(instance.state),
  'methods': ?PaymentAccountView._write_methods(instance.methods),
  'currencies': ?instance.currencies,
  'credentials': ?instance.credentials?.map((e) => e.toJson()).toList(),
  'notificationAddress': ?instance.notificationAddress,
  'connectedAt': ?PaymentAccountView._write_connectedAt(instance.connectedAt),
};
