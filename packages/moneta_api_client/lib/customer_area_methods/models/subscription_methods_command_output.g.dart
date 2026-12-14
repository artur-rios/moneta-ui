// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_methods_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionMethodsCommandOutput _$SubscriptionMethodsCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['defaultMethod', 'backupMethod'],
    disallowNullValues: const ['defaultMethod'],
  );
  return SubscriptionMethodsCommandOutput(
    defaultMethod: json['defaultMethod'] == null
        ? null
        : CustomerMethodView.fromJson(
            json['defaultMethod'] as Map<String, dynamic>,
          ),
    backupMethod: json['backupMethod'] == null
        ? null
        : CustomerMethodView.fromJson(
            json['backupMethod'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$SubscriptionMethodsCommandOutputToJson(
  SubscriptionMethodsCommandOutput instance,
) => <String, dynamic>{
  'defaultMethod': ?instance.defaultMethod?.toJson(),
  'backupMethod': ?instance.backupMethod?.toJson(),
};
