// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'choose_subscription_methods_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChooseSubscriptionMethodsCommand _$ChooseSubscriptionMethodsCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['defaultMethodId', 'backupMethodId']);
  return ChooseSubscriptionMethodsCommand(
    defaultMethodId: json['defaultMethodId'] as String?,
    backupMethodId: json['backupMethodId'] as String?,
  );
}

Map<String, dynamic> _$ChooseSubscriptionMethodsCommandToJson(
  ChooseSubscriptionMethodsCommand instance,
) => <String, dynamic>{
  'defaultMethodId': ?instance.defaultMethodId,
  'backupMethodId': ?instance.backupMethodId,
};
