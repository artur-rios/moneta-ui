// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'method_setup_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MethodSetupCommandOutput _$MethodSetupCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['setup', 'cardEntry', 'customerAction'],
    disallowNullValues: const ['setup'],
  );
  return MethodSetupCommandOutput(
    setup: json['setup'] == null
        ? null
        : MethodSetupView.fromJson(json['setup'] as Map<String, dynamic>),
    cardEntry: json['cardEntry'] == null
        ? null
        : CardEntryView.fromJson(json['cardEntry'] as Map<String, dynamic>),
    customerAction: json['customerAction'] as String?,
  );
}

Map<String, dynamic> _$MethodSetupCommandOutputToJson(
  MethodSetupCommandOutput instance,
) => <String, dynamic>{
  'setup': ?instance.setup?.toJson(),
  'cardEntry': ?instance.cardEntry?.toJson(),
  'customerAction': ?instance.customerAction,
};
