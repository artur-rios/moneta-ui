// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'turn_manual_pix_on_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TurnManualPixOnCommand _$TurnManualPixOnCommandFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['pixKey', 'receiverName', 'receiverCity'],
  );
  return TurnManualPixOnCommand(
    pixKey: json['pixKey'] as String?,
    receiverName: json['receiverName'] as String?,
    receiverCity: json['receiverCity'] as String?,
  );
}

Map<String, dynamic> _$TurnManualPixOnCommandToJson(
  TurnManualPixOnCommand instance,
) => <String, dynamic>{
  'pixKey': ?instance.pixKey,
  'receiverName': ?instance.receiverName,
  'receiverCity': ?instance.receiverCity,
};
