// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_price_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPriceOption _$CustomerPriceOptionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'productName',
      'interval',
      'amount',
      'currency',
      'perSeat',
      'current',
    ],
    disallowNullValues: const [
      'id',
      'interval',
      'amount',
      'perSeat',
      'current',
    ],
  );
  return CustomerPriceOption(
    id: json['id'] as String?,
    productName: json['productName'] as String?,
    interval: CustomerPriceOption._read_interval(json['interval']),
    amount: CustomerPriceOption._read_amount(json['amount']),
    currency: json['currency'] as String?,
    perSeat: json['perSeat'] as bool?,
    current: json['current'] as bool?,
  );
}

Map<String, dynamic> _$CustomerPriceOptionToJson(
  CustomerPriceOption instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'productName': ?instance.productName,
  'interval': ?CustomerPriceOption._write_interval(instance.interval),
  'amount': ?CustomerPriceOption._write_amount(instance.amount),
  'currency': ?instance.currency,
  'perSeat': ?instance.perSeat,
  'current': ?instance.current,
};
