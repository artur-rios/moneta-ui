// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_method_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerMethodView _$CustomerMethodViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'kind',
      'cardBrand',
      'cardLast4',
      'cardExpiry',
      'state',
    ],
    disallowNullValues: const ['id', 'kind', 'state'],
  );
  return CustomerMethodView(
    id: json['id'] as String?,
    kind: CustomerMethodView._read_kind(json['kind']),
    cardBrand: json['cardBrand'] as String?,
    cardLast4: json['cardLast4'] as String?,
    cardExpiry: json['cardExpiry'] as String?,
    state: CustomerMethodView._read_state(json['state']),
  );
}

Map<String, dynamic> _$CustomerMethodViewToJson(CustomerMethodView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'kind': ?CustomerMethodView._write_kind(instance.kind),
      'cardBrand': ?instance.cardBrand,
      'cardLast4': ?instance.cardLast4,
      'cardExpiry': ?instance.cardExpiry,
      'state': ?CustomerMethodView._write_state(instance.state),
    };
