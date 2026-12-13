// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'integrations_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntegrationsQueryOutput _$IntegrationsQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['integrations']);
  return IntegrationsQueryOutput(
    integrations: (json['integrations'] as List<dynamic>?)
        ?.map((e) => IntegrationView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$IntegrationsQueryOutputToJson(
  IntegrationsQueryOutput instance,
) => <String, dynamic>{
  'integrations': ?instance.integrations?.map((e) => e.toJson()).toList(),
};
