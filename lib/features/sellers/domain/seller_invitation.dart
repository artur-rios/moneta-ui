/// Platform → Seller invitations' models (UC-01), and the repository the presentation reaches the API through.
library;

/// A seller invitation's state, as of the list's reading.
enum InvitationStatus { open, accepted, revoked, expired }

/// A seller invitation in the platform admin's list (FR-PL-05).
class SellerInvitation {
  const SellerInvitation({
    required this.id,
    required this.email,
    required this.status,
    required this.expiresAt,
    this.alreadyRegistered = false,
    this.emailPending = false,
    this.emailGivenUp = false,
  });

  final String id;
  final String email;
  final InvitationStatus status;
  final DateTime expiresAt;

  /// Heimdall found the address registered: the invitee signs in rather than registers (UC-01 AF-05).
  final bool alreadyRegistered;

  /// Moneta's email waits for Hermes (AF-07).
  final bool emailPending;

  final bool emailGivenUp;
}

/// Why an invitation could not be sent or revoked.
enum InvitationProblem {
  invalidEmail,
  alreadyOpen,
  heimdallUnavailable,
  heimdallRefused,
  notFound,
  alreadyUsed,
  alreadyRevoked,
  alreadyExpired,
  unavailable,
}

/// `/api/platform/seller-invitations` (UC-01).
abstract interface class SellerInvitationsRepository {
  /// The newest invitations, up to the API's largest page; [status] keeps those in one state.
  Future<List<SellerInvitation>> list({InvitationStatus? status});

  /// Sends an invitation; null when it went.
  Future<InvitationProblem?> invite(String email);

  /// Revokes an open invitation; null when it was.
  Future<InvitationProblem?> revoke(String id);
}
