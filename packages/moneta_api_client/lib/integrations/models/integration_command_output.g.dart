// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'integration_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntegrationCommandOutput _$IntegrationCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['integration']);
  return IntegrationCommandOutput(
    integration: json['integration'] == null
        ? null
        : IntegrationView.fromJson(json['integration'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$IntegrationCommandOutputToJson(
  IntegrationCommandOutput instance,
) => <String, dynamic>{'integration': ?instance.integration?.toJson()};
