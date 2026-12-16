// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliveryCommandOutput _$DeliveryCommandOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['delivery']);
  return DeliveryCommandOutput(
    delivery: json['delivery'] == null
        ? null
        : WebhookDeliveryView.fromJson(
            json['delivery'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$DeliveryCommandOutputToJson(
  DeliveryCommandOutput instance,
) => <String, dynamic>{'delivery': ?instance.delivery?.toJson()};
