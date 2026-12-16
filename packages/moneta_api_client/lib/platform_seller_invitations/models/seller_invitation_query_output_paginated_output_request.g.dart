// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_invitation_query_output_paginated_output_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SellerInvitationQueryOutputPaginatedOutput$Request
_$SellerInvitationQueryOutputPaginatedOutput$RequestFromJson(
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
  return SellerInvitationQueryOutputPaginatedOutput$Request(
    messages: (json['messages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    errors: (json['errors'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    timestamp:
        SellerInvitationQueryOutputPaginatedOutput$Request._read_timestamp(
          json['timestamp'],
        ),
    data: (json['data'] as List<dynamic>?)
        ?.map(
          (e) =>
              SellerInvitationQueryOutput.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    pageNumber:
        SellerInvitationQueryOutputPaginatedOutput$Request._read_pageNumber(
          json['pageNumber'],
        ),
    pageSize: SellerInvitationQueryOutputPaginatedOutput$Request._read_pageSize(
      json['pageSize'],
    ),
    totalItems:
        SellerInvitationQueryOutputPaginatedOutput$Request._read_totalItems(
          json['totalItems'],
        ),
    nextPageToken: json['nextPageToken'] as String?,
  );
}

Map<String, dynamic> _$SellerInvitationQueryOutputPaginatedOutput$RequestToJson(
  SellerInvitationQueryOutputPaginatedOutput$Request instance,
) => <String, dynamic>{
  'messages': ?instance.messages,
  'errors': ?instance.errors,
  'timestamp':
      ?SellerInvitationQueryOutputPaginatedOutput$Request._write_timestamp(
        instance.timestamp,
      ),
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
  'pageNumber':
      ?SellerInvitationQueryOutputPaginatedOutput$Request._write_pageNumber(
        instance.pageNumber,
      ),
  'pageSize':
      ?SellerInvitationQueryOutputPaginatedOutput$Request._write_pageSize(
        instance.pageSize,
      ),
  'totalItems':
      ?SellerInvitationQueryOutputPaginatedOutput$Request._write_totalItems(
        instance.totalItems,
      ),
  'nextPageToken': ?instance.nextPageToken,
};
