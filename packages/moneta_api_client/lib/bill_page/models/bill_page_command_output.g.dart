// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_page_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BillPageCommandOutput _$BillPageCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['bill', 'cardEntry', 'customerAction'],
    disallowNullValues: const ['bill'],
  );
  return BillPageCommandOutput(
    bill: json['bill'] == null
        ? null
        : BillPageView.fromJson(json['bill'] as Map<String, dynamic>),
    cardEntry: json['cardEntry'] == null
        ? null
        : CardEntryView.fromJson(json['cardEntry'] as Map<String, dynamic>),
    customerAction: json['customerAction'] as String?,
  );
}

Map<String, dynamic> _$BillPageCommandOutputToJson(
  BillPageCommandOutput instance,
) => <String, dynamic>{
  'bill': ?instance.bill?.toJson(),
  'cardEntry': ?instance.cardEntry?.toJson(),
  'customerAction': ?instance.customerAction,
};
