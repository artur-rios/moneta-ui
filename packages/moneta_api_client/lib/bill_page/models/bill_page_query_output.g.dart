// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_page_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BillPageQueryOutput _$BillPageQueryOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['bill'],
    disallowNullValues: const ['bill'],
  );
  return BillPageQueryOutput(
    bill: json['bill'] == null
        ? null
        : BillPageView.fromJson(json['bill'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$BillPageQueryOutputToJson(
  BillPageQueryOutput instance,
) => <String, dynamic>{'bill': ?instance.bill?.toJson()};
