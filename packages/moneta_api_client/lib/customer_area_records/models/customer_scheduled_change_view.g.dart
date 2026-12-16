// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_scheduled_change_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerScheduledChangeView _$CustomerScheduledChangeViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'priceId',
      'productName',
      'unitAmount',
      'interval',
      'quantity',
      'at',
    ],
    disallowNullValues: const ['priceId', 'quantity', 'at'],
  );
  return CustomerScheduledChangeView(
    priceId: json['priceId'] as String?,
    productName: json['productName'] as String?,
    unitAmount: CustomerScheduledChangeView._read_unitAmount(
      json['unitAmount'],
    ),
    interval: CustomerScheduledChangeView._read_interval(json['interval']),
    quantity: CustomerScheduledChangeView._read_quantity(json['quantity']),
    at: CustomerScheduledChangeView._read_at(json['at']),
  );
}

Map<String, dynamic> _$CustomerScheduledChangeViewToJson(
  CustomerScheduledChangeView instance,
) => <String, dynamic>{
  'priceId': ?instance.priceId,
  'productName': ?instance.productName,
  'unitAmount': ?CustomerScheduledChangeView._write_unitAmount(
    instance.unitAmount,
  ),
  'interval': ?CustomerScheduledChangeView._write_interval(instance.interval),
  'quantity': ?CustomerScheduledChangeView._write_quantity(instance.quantity),
  'at': ?CustomerScheduledChangeView._write_at(instance.at),
};
