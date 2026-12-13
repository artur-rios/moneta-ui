// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductView _$ProductViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'id',
      'name',
      'description',
      'kind',
      'archivedAt',
      'prices',
    ],
    disallowNullValues: const ['id', 'kind'],
  );
  return ProductView(
    id: json['id'] as String?,
    name: json['name'] as String?,
    description: json['description'] as String?,
    kind: ProductView._read_kind(json['kind']),
    archivedAt: ProductView._read_archivedAt(json['archivedAt']),
    prices: (json['prices'] as List<dynamic>?)
        ?.map((e) => PriceView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$ProductViewToJson(ProductView instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'name': ?instance.name,
      'description': ?instance.description,
      'kind': ?ProductView._write_kind(instance.kind),
      'archivedAt': ?ProductView._write_archivedAt(instance.archivedAt),
      'prices': ?instance.prices?.map((e) => e.toJson()).toList(),
    };
