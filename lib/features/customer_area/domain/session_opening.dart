import '../../../shared/cancellation.dart';
import '../../../shared/plan_change.dart';
import '../../../shared/session/customer_session.dart';
import 'bill_payment.dart';
import 'card_setup.dart';
import 'customer_records.dart';
import 'customer_refund.dart';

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

  /// The session's customer's subscriptions, newest first (UC-39 step 1).
  Future<List<CustomerSubscription>> subscriptions();

  /// The session's customer's bills, the latest due first (UC-39 step 2).
  Future<List<CustomerBill>> bills();

  /// One of the customer's receipts (UC-36 step 2); null when the API could not answer it.
  Future<CustomerReceipt?> receipt(String receiptId);

  /// The session's customer's billing details (UC-39 step 3).
  Future<CustomerDetails> details();

  /// Saves the customer's billing details (UC-39 step 3, AF-02).
  Future<DetailsSaving> saveDetails({
    required String name,
    required String billingCountry,
    String? taxNumber,
  });

  /// Ends the session in the API (UC-39 step 5); a failure is not the customer's to see.
  Future<void> signOut();

  /// The prices the subscription [subscriptionId] may move to (UC-28 step 1).
  Future<List<PriceOption>> changePrices(String subscriptionId);

  /// Moves the subscription [subscriptionId] to [priceId] and [quantity] seats (UC-28).
  Future<PlanChangeOutcome> changePlan(
    String subscriptionId, {
    required String priceId,
    required int quantity,
  });

  /// UC-33: refunds one of the customer's payments in full, within 7 days of it.
  Future<CustomerRefundOutcome> refundPayment(String paymentId);

  /// Cancels the subscription [subscriptionId] now, or at the end of its period (UC-29 steps 1 to 3).
  Future<CancellationOutcome> cancelSubscription(
    String subscriptionId, {
    required bool immediately,
  });

  /// Undoes a cancellation at the end of the period (UC-29 step 5).
  Future<CancellationOutcome> undoCancellation(String subscriptionId);

  /// Pays the overdue bill [billId] with the saved card [methodId] (UC-30).
  Future<SavedCardPayment> payBill(String billId, String methodId);

  /// The customer's saved payment methods, newest first (UC-31).
  Future<List<CustomerMethod>> methods();

  /// Starts adding a card for [subscriptionId], with the card fields (UC-31 steps 1 and 2).
  Future<CardSetupAnswer> startCardSetup(String subscriptionId);

  /// The card fields again, from the next account when one failed (UC-31 AF-01).
  Future<CardSetupAnswer> prepareSetupCard(String setupId);

  /// Saves the card the fields gave (UC-31 step 5).
  Future<CardSetupAnswer> saveCard(String setupId, String entryToken);

  /// Reads the card's confirmation again after the bank's step (UC-31 AF-09).
  Future<CardSetupAnswer> refreshCardSetup(String setupId);

  /// Removes the saved method [methodId] (UC-32).
  Future<MethodRemoval> removeMethod(String methodId);

  /// Sets the default and optional backup of [subscriptionId] (UC-31 step 6).
  Future<MethodChoice> chooseMethods(
    String subscriptionId, {
    required String defaultMethodId,
    String? backupMethodId,
  });
}
