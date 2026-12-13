// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductCommandOutput _$ProductCommandOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['id', 'name', 'description', 'kind', 'archivedAt'],
    disallowNullValues: const ['id', 'kind'],
  );
  return ProductCommandOutput(
    id: json['id'] as String?,
    name: json['name'] as String?,
    description: json['description'] as String?,
    kind: ProductCommandOutput._read_kind(json['kind']),
    archivedAt: ProductCommandOutput._read_archivedAt(json['archivedAt']),
  );
}

Map<String, dynamic> _$ProductCommandOutputToJson(
  ProductCommandOutput instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'name': ?instance.name,
  'description': ?instance.description,
  'kind': ?ProductCommandOutput._write_kind(instance.kind),
  'archivedAt': ?ProductCommandOutput._write_archivedAt(instance.archivedAt),
};
