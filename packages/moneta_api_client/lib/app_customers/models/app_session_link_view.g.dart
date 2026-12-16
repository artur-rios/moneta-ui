// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_session_link_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSessionLinkView _$AppSessionLinkViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['url', 'expiresAt'],
    disallowNullValues: const ['expiresAt'],
  );
  return AppSessionLinkView(
    url: json['url'] as String?,
    expiresAt: AppSessionLinkView._read_expiresAt(json['expiresAt']),
  );
}

Map<String, dynamic> _$AppSessionLinkViewToJson(AppSessionLinkView instance) =>
    <String, dynamic>{
      'url': ?instance.url,
      'expiresAt': ?AppSessionLinkView._write_expiresAt(instance.expiresAt),
    };
