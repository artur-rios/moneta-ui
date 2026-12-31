// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_pix_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualPixQueryOutput _$ManualPixQueryOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['on', 'pixKey', 'receiverName', 'receiverCity'],
    disallowNullValues: const ['on'],
  );
  return ManualPixQueryOutput(
    on2: json['on'] as bool?,
    pixKey: json['pixKey'] as String?,
    receiverName: json['receiverName'] as String?,
    receiverCity: json['receiverCity'] as String?,
  );
}

Map<String, dynamic> _$ManualPixQueryOutputToJson(
  ManualPixQueryOutput instance,
) => <String, dynamic>{
  'on': ?instance.on2,
  'pixKey': ?instance.pixKey,
  'receiverName': ?instance.receiverName,
  'receiverCity': ?instance.receiverCity,
};
