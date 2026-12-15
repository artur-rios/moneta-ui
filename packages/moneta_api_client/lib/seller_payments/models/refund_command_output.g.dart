// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_command_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefundCommandOutput _$RefundCommandOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['refund'],
    disallowNullValues: const ['refund'],
  );
  return RefundCommandOutput(
    refund: json['refund'] == null
        ? null
        : AppRefundView.fromJson(json['refund'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$RefundCommandOutputToJson(
  RefundCommandOutput instance,
) => <String, dynamic>{'refund': ?instance.refund?.toJson()};
