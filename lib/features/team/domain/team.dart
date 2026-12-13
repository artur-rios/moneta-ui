/// A seller's team (UC-04): its members and open member invitations, and the repository the presentation reaches the
/// API through.
library;

import '../../../shared/session/sellers.dart';

/// A member, with their name and email as Heimdall last gave them.
class TeamMember {
  const TeamMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String? name;
  final String email;
  final SellerRole role;
}

/// An open member invitation.
class PendingInvitation {
  const PendingInvitation({
    required this.id,
    required this.email,
    required this.role,
    required this.expiresAt,
    required this.alreadyRegistered,
    required this.emailPending,
  });

  final String id;
  final String email;
  final SellerRole role;
  final DateTime expiresAt;

  /// Heimdall found the address registered: the invitee only signs in (UC-04 AF-04).
  final bool alreadyRegistered;

  /// Moneta's email has not gone yet; it is retried (UC-04 AF-06).
  final bool emailPending;
}

class Team {
  const Team({required this.members, required this.invitations});

  final List<TeamMember> members;
  final List<PendingInvitation> invitations;
}

/// Why an invitation or a revocation did not go through.
enum TeamProblem {
  invalidEmail,
  alreadyMember,
  alreadyInvited,
  roleForbids,
  suspended,
  notFound,
  alreadyUsed,
  alreadyRevoked,
  alreadyExpired,
  heimdallUnavailable,
  heimdallRefused,
  memberNotFound,
  lastOwner,
  noLongerMember,
  unavailable,
}

/// Reading the team of a seller the person was removed from, or left (UC-06 AF-05).
class NoLongerMember implements Exception {
  const NoLongerMember();
}

/// `/api/sellers/{sellerId}/members` and `/member-invitations` (UC-04).
abstract interface class TeamRepository {
  Future<Team> read(String sellerId);

  /// Invites [email] as [role]; null when it was sent.
  Future<TeamProblem?> invite(String sellerId, String email, SellerRole role);

  /// Revokes an open invitation; null when it was.
  Future<TeamProblem?> revoke(String sellerId, String invitationId);

  /// Gives a member another role (UC-06); null when it was saved.
  Future<TeamProblem?> changeRole(
    String sellerId,
    String memberId,
    SellerRole role,
  );

  /// Removes a member (UC-06); null when they were.
  Future<TeamProblem?> remove(String sellerId, String memberId);

  /// The person leaves the seller (UC-06); null when they did.
  Future<TeamProblem?> leave(String sellerId);
}
