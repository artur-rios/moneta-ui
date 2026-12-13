// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_seller_query_output_paginated_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformSellerQueryOutputPaginatedOutput$Request
_$PlatformSellerQueryOutputPaginatedOutput$RequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'messages',
      'errors',
      'timestamp',
      'data',
      'pageNumber',
      'pageSize',
      'totalItems',
      'nextPageToken',
    ],
    disallowNullValues: const [
      'timestamp',
      'pageNumber',
      'pageSize',
      'totalItems',
    ],
  );
  return PlatformSellerQueryOutputPaginatedOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp: PlatformSellerQueryOutputPaginatedOutput$Request._read_timestamp(
      json['timestamp'],
    ),
    data: (json['data'] as List<dynamic>?)
        ?.map(
          (e) => PlatformSellerQueryOutput.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    pageNumber:
        PlatformSellerQueryOutputPaginatedOutput$Request._read_pageNumber(
          json['pageNumber'],
        ),
    pageSize: PlatformSellerQueryOutputPaginatedOutput$Request._read_pageSize(
      json['pageSize'],
    ),
    totalItems:
        PlatformSellerQueryOutputPaginatedOutput$Request._read_totalItems(
          json['totalItems'],
        ),
    nextPageToken: json['nextPageToken'] as String?,
  );
}

Map<String, dynamic> _$PlatformSellerQueryOutputPaginatedOutput$RequestToJson(
  PlatformSellerQueryOutputPaginatedOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?PlatformSellerQueryOutputPaginatedOutput$Request._write_timestamp(
        instance.timestamp,
      ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
  'pageNumber':
      ?PlatformSellerQueryOutputPaginatedOutput$Request._write_pageNumber(
        instance.pageNumber,
      ),
  'pageSize': ?PlatformSellerQueryOutputPaginatedOutput$Request._write_pageSize(
    instance.pageSize,
  ),
  'totalItems':
      ?PlatformSellerQueryOutputPaginatedOutput$Request._write_totalItems(
        instance.totalItems,
      ),
  'nextPageToken': ?instance.nextPageToken,
};
