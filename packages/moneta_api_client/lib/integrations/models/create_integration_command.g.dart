// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_integration_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateIntegrationCommand _$CreateIntegrationCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['name']);
  return CreateIntegrationCommand(name: json['name'] as String?);
}

Map<String, dynamic> _$CreateIntegrationCommandToJson(
  CreateIntegrationCommand instance,
) => <String, dynamic>{'name': ?instance.name};
