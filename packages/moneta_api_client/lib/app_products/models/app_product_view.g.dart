// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_product_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppProductView _$AppProductViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'name', 'description', 'kind', 'prices'],
    disallowNullValues: const ['id', 'kind'],
  );
  return AppProductView(
    id: json['id'] as String?,
    name: json['name'] as String?,
    description: json['description'] as String?,
    kind: AppProductView._read_kind(json['kind']),
    prices: (json['prices'] as List<dynamic>?)
        ?.map((e) => AppPriceView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$AppProductViewToJson(AppProductView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'name': ?instance.name,
      'description': ?instance.description,
      'kind': ?AppProductView._write_kind(instance.kind),
      'prices': ?instance.prices?.map((e) => e.toJson()).toList(),
    };
