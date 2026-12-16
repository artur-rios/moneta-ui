// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_subscription_view_i_read_only_list_data_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSubscriptionViewIReadOnlyListDataOutput$Request
_$CustomerSubscriptionViewIReadOnlyListDataOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['messages', 'errors', 'timestamp', 'data'],
    disallowNullValues: const ['timestamp'],
  );
  return CustomerSubscriptionViewIReadOnlyListDataOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp:
        CustomerSubscriptionViewIReadOnlyListDataOutput$Request._read_timestamp(
          json['timestamp'],
        ),
    data: (json['data'] as List<dynamic>?)
        ?.map(
          (e) => CustomerSubscriptionView.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic>
_$CustomerSubscriptionViewIReadOnlyListDataOutput$RequestToJson(
  CustomerSubscriptionViewIReadOnlyListDataOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?CustomerSubscriptionViewIReadOnlyListDataOutput$Request._write_timestamp(
        instance.timestamp,
      ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};
