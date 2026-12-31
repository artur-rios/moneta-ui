// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_pix_payments_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualPixPaymentsQueryOutput _$ManualPixPaymentsQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['payments', 'more'],
    disallowNullValues: const ['more'],
  );
  return ManualPixPaymentsQueryOutput(
    payments: (json['payments'] as List<dynamic>?)
        ?.map((e) => ManualPixPaymentView.fromJson(e as Map<String, dynamic>))
        .toList(),
    more: json['more'] as bool?,
  );
}

Map<String, dynamic> _$ManualPixPaymentsQueryOutputToJson(
  ManualPixPaymentsQueryOutput instance,
) => <String, dynamic>{
  'payments': ?instance.payments?.map((e) => e.toJson()).toList(),
  'more': ?instance.more,
};
