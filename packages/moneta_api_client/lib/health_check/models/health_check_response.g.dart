// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_check_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthCheckResponse _$HealthCheckResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['status', 'checks']);
  return HealthCheckResponse(
    status: json['status'] as String?,
    checks: (json['checks'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
  );
}

Map<String, dynamic> _$HealthCheckResponseToJson(
  HealthCheckResponse instance,
) => <String, dynamic>{'status': ?instance.status, 'checks': ?instance.checks};
