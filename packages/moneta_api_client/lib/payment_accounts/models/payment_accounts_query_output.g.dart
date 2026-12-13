// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_accounts_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentAccountsQueryOutput _$PaymentAccountsQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['accounts']);
  return PaymentAccountsQueryOutput(
    accounts: (json['accounts'] as List<dynamic>?)
        ?.map((e) => PaymentAccountView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$PaymentAccountsQueryOutputToJson(
  PaymentAccountsQueryOutput instance,
) => <String, dynamic>{
  'accounts': ?instance.accounts?.map((e) => e.toJson()).toList(),
};
