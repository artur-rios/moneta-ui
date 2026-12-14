import '../../../shared/session/customer_session.dart';

/// What opening a session link came to (UC-37 step 4).
sealed class SessionOpening {
  const SessionOpening();
}

/// The link opened a customer session.
final class SessionOpened extends SessionOpening {
  const SessionOpened(this.session);

  final CustomerSession session;
}

/// AF-03: the link was used, expired, or never existed; the API tells these apart for nobody.
final class LinkRefused extends SessionOpening {
  const LinkRefused();
}

/// The API could not be reached, or answered otherwise.
final class OpeningUnavailable extends SessionOpening {
  const OpeningUnavailable();
}

/// What asking for a sign-in link by email came to (UC-38).
enum LinkRequestOutcome {
  /// The one answer, whether or not the email is a customer's (step 2, AF-01).
  sent,

  /// AF-03: the API refused the address.
  invalidEmail,

  /// NFR-11: the email, or this address, asked too often.
  tooMany,

  /// The API could not be reached, or answered otherwise.
  unavailable,
}

/// The customer area's calls to the API.
abstract interface class CustomerAreaRepository {
  /// Opens a customer session from a session link's [token] (FR-CA-03).
  Future<SessionOpening> openSession(String token);

  /// Asks for a sign-in link for [email] in the customer area of the seller [sellerId] (FR-CA-02).
  Future<LinkRequestOutcome> requestLink(String sellerId, String email);
}
