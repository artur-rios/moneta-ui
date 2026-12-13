// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_product_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateProductCommand _$CreateProductCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['name', 'description', 'kind']);
  return CreateProductCommand(
    name: json['name'] as String?,
    description: json['description'] as String?,
    kind: json['kind'] as String?,
  );
}

Map<String, dynamic> _$CreateProductCommandToJson(
  CreateProductCommand instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'description': ?instance.description,
  'kind': ?instance.kind,
};
