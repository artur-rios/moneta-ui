// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_session_link_view_data_output_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSessionLinkViewDataOutput$Response
_$AppSessionLinkViewDataOutput$ResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'success', 'data'],
    disallowNullValues: const ['timestamp', 'success'],
  );
  return AppSessionLinkViewDataOutput$Response(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppSessionLinkViewDataOutput$Response._read_timestamp(
      json['timestamp'],
    ),
    success: json['success'] as bool?,
    data: json['data'] == null
        ? null
        : AppSessionLinkView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppSessionLinkViewDataOutput$ResponseToJson(
  AppSessionLinkViewDataOutput$Response instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppSessionLinkViewDataOutput$Response._write_timestamp(
    instance.timestamp,
  ),
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};
