// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_product_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProductCommand _$UpdateProductCommandFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['name', 'description', 'kind']);
  return UpdateProductCommand(
    name: json['name'] as String?,
    description: json['description'] as String?,
    kind: json['kind'] as String?,
  );
}

Map<String, dynamic> _$UpdateProductCommandToJson(
  UpdateProductCommand instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'description': ?instance.description,
  'kind': ?instance.kind,
};
