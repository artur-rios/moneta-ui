// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_key_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiKeyCommandOutput _$ApiKeyCommandOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['key', 'secret']);
  return ApiKeyCommandOutput(
    key: json['key'] == null
        ? null
        : ApiKeyView.fromJson(json['key'] as Map<String, dynamic>),
    secret: json['secret'] as String?,
  );
}

Map<String, dynamic> _$ApiKeyCommandOutputToJson(
  ApiKeyCommandOutput instance,
) => <String, dynamic>{
  'key': ?instance.key?.toJson(),
  'secret': ?instance.secret,
};
