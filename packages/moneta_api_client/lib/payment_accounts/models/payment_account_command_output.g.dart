// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_account_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentAccountCommandOutput _$PaymentAccountCommandOutputFromJson(
  Map<String, dynamic> json,
) {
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
  return PaymentAccountCommandOutput(
    id: json['id'] as String?,
    company: json['company'] as String?,
    state: PaymentAccountCommandOutput._read_state(json['state']),
    methods: PaymentAccountCommandOutput._read_methods(json['methods']),
    currencies: (json['currencies'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    credentials: (json['credentials'] as List<dynamic>?)
        ?.map((e) => PaymentCredentialHint.fromJson(e as Map<String, dynamic>))
        .toList(),
    notificationAddress: json['notificationAddress'] as String?,
    connectedAt: PaymentAccountCommandOutput._read_connectedAt(
      json['connectedAt'],
    ),
  );
}

Map<String, dynamic> _$PaymentAccountCommandOutputToJson(
  PaymentAccountCommandOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'company': ?instance.company,
  'state': ?PaymentAccountCommandOutput._write_state(instance.state),
  'methods': ?PaymentAccountCommandOutput._write_methods(instance.methods),
  'currencies': ?instance.currencies,
  'credentials': ?instance.credentials?.map((e) => e.toJson()).toList(),
  'notificationAddress': ?instance.notificationAddress,
  'connectedAt': ?PaymentAccountCommandOutput._write_connectedAt(
    instance.connectedAt,
  ),
};
