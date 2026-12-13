import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../../shared/session/sellers.dart';
import '../domain/team.dart';

final teamRepositoryProvider = Provider<TeamRepository>(
  (ref) => ApiTeamRepository(ref.watch(apiProvider)),
);

/// [TeamRepository] over the generated client.
class ApiTeamRepository implements TeamRepository {
  ApiTeamRepository(this._api);

  /// The API's messages the page tells apart (Moneta's MemberInvitationMessages and SellerAccessMessages).
  static const _problems = <String, TeamProblem>{
    'Email is required.': TeamProblem.invalidEmail,
    'Email is not a valid address.': TeamProblem.invalidEmail,
    'This address is already a member of the seller.':
        TeamProblem.alreadyMember,
    'This address already has an open invitation to the seller.':
        TeamProblem.alreadyInvited,
    'Your role in this seller does not allow this.': TeamProblem.roleForbids,
    'This seller is suspended: it can be read, not changed.':
        TeamProblem.suspended,
    'This seller does not exist.': TeamProblem.notFound,
    'Member invitation not found.': TeamProblem.notFound,
    'This invitation was already used.': TeamProblem.alreadyUsed,
    'This invitation was already revoked.': TeamProblem.alreadyRevoked,
    'This invitation has already expired.': TeamProblem.alreadyExpired,
    'Heimdall is unavailable, so the invitation was not sent. Try again later.':
        TeamProblem.heimdallUnavailable,
    'Member not found.': TeamProblem.memberNotFound,
    'The seller must keep an Owner: make another member an Owner first.':
        TeamProblem.lastOwner,
    _noLongerMember: TeamProblem.noLongerMember,
  };

  static const _noLongerMember = 'You are no longer a member of this seller.';

  final api.Api _api;

  @override
  Future<Team> read(String sellerId) async {
    final api.MembersQueryOutput? data;
    try {
      data = (await _api.sellerMembers.sellerMembersList(sellerId: sellerId))
          .data;
    } on Object catch (error) {
      if (ApiFailure.from(error).has(_noLongerMember)) {
        throw const NoLongerMember();
      }
      rethrow;
    }
    return Team(
      members: [
        for (final member in data?.members ?? const <api.MemberQueryOutput>[])
          if (member.id != null && member.email != null)
            TeamMember(
              id: member.id!,
              name: member.name,
              email: member.email!,
              role: _role(member.role),
            ),
      ],
      invitations: [
        for (final invitation
            in data?.invitations ?? const <api.MemberInvitationQueryOutput>[])
          if (invitation.id != null &&
              invitation.email != null &&
              invitation.expiresAt != null)
            PendingInvitation(
              id: invitation.id!,
              email: invitation.email!,
              role: _role(invitation.role),
              expiresAt: invitation.expiresAt!,
              alreadyRegistered:
                  invitation.heimdallResult ==
                  api.HeimdallInvitationResult.alreadyRegistered,
              emailPending:
                  invitation.emailState == api.OutgoingEmailState.pending,
            ),
      ],
    );
  }

  @override
  Future<TeamProblem?> invite(String sellerId, String email, SellerRole role) =>
      _attempt(
        () => _api.sellerMembers.sellerMembersInvite(
          sellerId: sellerId,
          body: api.InviteMemberCommand(
            email: email.trim(),
            role: _roleName(role),
          ),
        ),
      );

  @override
  Future<TeamProblem?> revoke(String sellerId, String invitationId) => _attempt(
    () => _api.sellerMembers.sellerMembersRevoke(
      sellerId: sellerId,
      id: invitationId,
    ),
  );

  @override
  Future<TeamProblem?> changeRole(
    String sellerId,
    String memberId,
    SellerRole role,
  ) => _attempt(
    () => _api.sellerMembers.sellerMembersChangeRole(
      sellerId: sellerId,
      id: memberId,
      body: api.ChangeMemberRoleCommand(role: _roleName(role)),
    ),
  );

  @override
  Future<TeamProblem?> remove(String sellerId, String memberId) => _attempt(
    () => _api.sellerMembers.sellerMembersRemove(
      sellerId: sellerId,
      id: memberId,
    ),
  );

  @override
  Future<TeamProblem?> leave(String sellerId) =>
      _attempt(() => _api.sellerMembers.sellerMembersLeave(sellerId: sellerId));

  Future<TeamProblem?> _attempt(Future<Object?> Function() call) async {
    try {
      await call();
      return null;
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      for (final MapEntry(key: message, value: problem) in _problems.entries) {
        if (failure.has(message)) {
          return problem;
        }
      }
      return failure.status == 503
          ? TeamProblem.heimdallRefused
          : TeamProblem.unavailable;
    }
  }

  static SellerRole _role(api.MemberRole? role) => switch (role) {
    api.MemberRole.owner => SellerRole.owner,
    api.MemberRole.admin => SellerRole.admin,
    _ => SellerRole.viewer,
  };

  /// The API's name of [role].
  static String _roleName(SellerRole role) => apiRoleName(role);
}

/// "Owner", "Admin" or "Viewer", as the API names roles.
String apiRoleName(SellerRole role) => switch (role) {
  SellerRole.owner => 'Owner',
  SellerRole.admin => 'Admin',
  SellerRole.viewer => 'Viewer',
};
