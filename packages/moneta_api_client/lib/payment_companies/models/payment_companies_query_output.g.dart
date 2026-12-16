// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_companies_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCompaniesQueryOutput _$PaymentCompaniesQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['companies']);
  return PaymentCompaniesQueryOutput(
    companies: (json['companies'] as List<dynamic>?)
        ?.map(
          (e) => PaymentCompanyQueryOutput.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic> _$PaymentCompaniesQueryOutputToJson(
  PaymentCompaniesQueryOutput instance,
) => <String, dynamic>{
  'companies': ?instance.companies?.map((e) => e.toJson()).toList(),
};
