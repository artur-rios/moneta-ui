// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_page_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BillPageView _$BillPageViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'state',
      'payable',
      'sellerName',
      'productName',
      'subscriptionState',
      'currency',
      'total',
      'dueAt',
      'periodStart',
      'periodEnd',
      'lines',
    ],
    disallowNullValues: const ['id', 'state', 'payable', 'total', 'dueAt'],
  );
  return BillPageView(
    id: json['id'] as String?,
    state: BillPageView._read_state(json['state']),
    payable: json['payable'] as bool?,
    sellerName: json['sellerName'] as String?,
    productName: json['productName'] as String?,
    subscriptionState: BillPageView._read_subscriptionState(
      json['subscriptionState'],
    ),
    currency: json['currency'] as String?,
    total: BillPageView._read_total(json['total']),
    dueAt: BillPageView._read_dueAt(json['dueAt']),
    periodStart: BillPageView._read_periodStart(json['periodStart']),
    periodEnd: BillPageView._read_periodEnd(json['periodEnd']),
    lines: (json['lines'] as List<dynamic>?)
        ?.map((e) => AppBillLine.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$BillPageViewToJson(BillPageView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'state': ?BillPageView._write_state(instance.state),
      'payable': ?instance.payable,
      'sellerName': ?instance.sellerName,
      'productName': ?instance.productName,
      'subscriptionState': ?BillPageView._write_subscriptionState(
        instance.subscriptionState,
      ),
      'currency': ?instance.currency,
      'total': ?BillPageView._write_total(instance.total),
      'dueAt': ?BillPageView._write_dueAt(instance.dueAt),
      'periodStart': ?BillPageView._write_periodStart(instance.periodStart),
      'periodEnd': ?BillPageView._write_periodEnd(instance.periodEnd),
      'lines': ?instance.lines?.map((e) => e.toJson()).toList(),
    };
