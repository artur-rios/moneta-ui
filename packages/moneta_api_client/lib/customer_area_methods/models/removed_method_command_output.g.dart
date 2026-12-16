// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'removed_method_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RemovedMethodCommandOutput _$RemovedMethodCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['method'],
    disallowNullValues: const ['method'],
  );
  return RemovedMethodCommandOutput(
    method: json['method'] == null
        ? null
        : CustomerMethodView.fromJson(json['method'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$RemovedMethodCommandOutputToJson(
  RemovedMethodCommandOutput instance,
) => <String, dynamic>{'method': ?instance.method?.toJson()};
