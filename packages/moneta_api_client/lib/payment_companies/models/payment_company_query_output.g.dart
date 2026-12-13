// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_company_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCompanyQueryOutput _$PaymentCompanyQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['company', 'fields']);
  return PaymentCompanyQueryOutput(
    company: json['company'] as String?,
    fields: (json['fields'] as List<dynamic>?)
        ?.map(
          (e) => PaymentCredentialFieldQueryOutput.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
  );
}

Map<String, dynamic> _$PaymentCompanyQueryOutputToJson(
  PaymentCompanyQueryOutput instance,
) => <String, dynamic>{
  'company': ?instance.company,
  'fields': ?instance.fields?.map((e) => e.toJson()).toList(),
};
