/// An invitation link's models (UC-02, UC-05), and the repository the presentation reaches the API through.
library;

import '../../../shared/session/sellers.dart';

/// What a link invites to: creating a seller (UC-02), or joining one (UC-05).
enum InvitationKind { seller, member }

/// An open invitation, as its link shows it.
class Invitation {
  const Invitation({
    required this.email,
    required this.expiresAt,
    this.kind = InvitationKind.seller,
    this.sellerName,
    this.role,
  });

  /// The address it was sent to, which the person must sign in with.
  final String email;
  final DateTime expiresAt;
  final InvitationKind kind;

  /// The seller a member invitation joins, and the role it offers.
  final String? sellerName;
  final SellerRole? role;
}

/// Why an invitation cannot be read or accepted.
enum InvitationRefusal {
  notFound,
  used,
  revoked,
  expired,
  otherAddress,
  alreadyMember,
  unavailable,
}

/// What is wrong with a field of the seller's form.
enum FieldProblem { required, tooLong, unknown }

/// Reading a link.
sealed class InvitationLookup {
  const InvitationLookup();
}

final class InvitationFound extends InvitationLookup {
  const InvitationFound(this.invitation);

  final Invitation invitation;
}

final class InvitationUnusable extends InvitationLookup {
  const InvitationUnusable(this.refusal);

  final InvitationRefusal refusal;
}

/// Accepting a seller invitation.
sealed class Acceptance {
  const Acceptance();
}

final class SellerCreated extends Acceptance {
  const SellerCreated(this.sellerId);

  final String sellerId;
}

/// The person joined a seller through a member invitation (UC-05).
final class SellerJoined extends Acceptance {
  const SellerJoined(this.sellerId);

  final String sellerId;
}

final class AcceptanceRefused extends Acceptance {
  const AcceptanceRefused(this.refusal);

  final InvitationRefusal refusal;
}

/// The API refused the form (UC-02 AF-05); each field's problem, or null when it is fine.
final class AcceptanceInvalid extends Acceptance {
  const AcceptanceInvalid({this.name, this.country});

  final FieldProblem? name;
  final FieldProblem? country;
}

/// `/api/invitations/{token}` (UC-02).
abstract interface class InvitationsRepository {
  Future<InvitationLookup> read(String token);

  /// Creates the seller named [name] in [country], an ISO 3166-1 alpha-2 code.
  Future<Acceptance> accept(String token, String name, String country);

  /// Joins the seller of a member invitation, in its role.
  Future<Acceptance> join(String token);
}
