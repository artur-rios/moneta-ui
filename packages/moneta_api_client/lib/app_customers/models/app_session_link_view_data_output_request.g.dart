// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_session_link_view_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSessionLinkViewDataOutput$Request
_$AppSessionLinkViewDataOutput$RequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return AppSessionLinkViewDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: AppSessionLinkViewDataOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: json['data'] == null
        ? null
        : AppSessionLinkView.fromJson(json['data'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AppSessionLinkViewDataOutput$RequestToJson(
  AppSessionLinkViewDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp': ?AppSessionLinkViewDataOutput$Request._write_timestamp(
    instance.timestamp,
  ),
  'data': ?instance.data?.toJson(),
};
