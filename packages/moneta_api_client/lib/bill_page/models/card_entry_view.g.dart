// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_entry_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CardEntryView _$CardEntryViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'company',
      'clientKey',
      'clientData',
      'mode',
      'amount',
      'currency',
    ],
    disallowNullValues: const ['amount'],
  );
  return CardEntryView(
    company: json['company'] as String?,
    clientKey: json['clientKey'] as String?,
    clientData: (json['clientData'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    mode: json['mode'] as String?,
    amount: CardEntryView._read_amount(json['amount']),
    currency: json['currency'] as String?,
  );
}

Map<String, dynamic> _$CardEntryViewToJson(CardEntryView instance) =>
    <String, dynamic>{
      'company': ?instance.company,
      'clientKey': ?instance.clientKey,
      'clientData': ?instance.clientData,
      'mode': ?instance.mode,
      'amount': ?CardEntryView._write_amount(instance.amount),
      'currency': ?instance.currency,
    };
