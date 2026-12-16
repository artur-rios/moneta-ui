// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'members_query_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MembersQueryOutput _$MembersQueryOutputFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['members', 'invitations']);
  return MembersQueryOutput(
    members: (json['members'] as List<dynamic>?)
        ?.map((e) => MemberQueryOutput.fromJson(e as Map<String, dynamic>))
        .toList(),
    invitations: (json['invitations'] as List<dynamic>?)
        ?.map(
          (e) =>
              MemberInvitationQueryOutput.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic> _$MembersQueryOutputToJson(MembersQueryOutput instance) =>
    <String, dynamic>{
      'members': ?instance.members?.map((e) => e.toJson()).toList(),
      'invitations': ?instance.invitations?.map((e) => e.toJson()).toList(),
    };
