// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'products_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductsQueryOutput _$ProductsQueryOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['products']);
  return ProductsQueryOutput(
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => ProductView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$ProductsQueryOutputToJson(
  ProductsQueryOutput instance,
) => <String, dynamic>{
  'products': ?instance.products?.map((e) => e.toJson()).toList(),
};
