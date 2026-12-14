// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deliveries_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliveriesQueryOutput _$DeliveriesQueryOutputFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['deliveries']);
  return DeliveriesQueryOutput(
    deliveries: (json['deliveries'] as List<dynamic>?)
        ?.map((e) => WebhookDeliveryView.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$DeliveriesQueryOutputToJson(
  DeliveriesQueryOutput instance,
) => <String, dynamic>{
  'deliveries': ?instance.deliveries?.map((e) => e.toJson()).toList(),
};
