/// The manual Pix payments a seller's members confirm or reject by hand (UC-24), and the repository the presentation
/// reaches the API through.
library;

/// A manual Pix payment waiting for a member's answer (UC-24 step 6): a customer chose Pix on a checkout and was
/// shown the seller's key, and the seller looks for the money in their bank account by its amount and reference.
class ManualPixPayment {
  const ManualPixPayment({
    required this.id,
    required this.amount,
    required this.currency,
    required this.reference,
    required this.createdAt,
    required this.checkoutEnded,
    this.customerName,
    this.customerEmail,
    this.productName,
  });

  final String id;

  /// In minor units.
  final int amount;
  final String currency;

  /// The reference its Pix code carries, as the seller's bank shows it.
  final String reference;
  final DateTime createdAt;

  /// Null once the customer's personal data was deleted.
  final String? customerName;
  final String? customerEmail;
  final String? productName;

  /// AF-06: its checkout expired or was canceled. Confirming it records the payment and starts nothing: the money
  /// must be returned to the customer outside Moneta.
  final bool checkoutEnded;
}

/// UC-24 step 6: the payments waiting, the one waiting longest first; [more] when the list was cut.
class ManualPixPayments {
  const ManualPixPayments({required this.payments, required this.more});

  final List<ManualPixPayment> payments;
  final bool more;
}

/// What a confirmation or a rejection came to.
sealed class ManualPixAnswer {
  const ManualPixAnswer();
}

/// Done. [returnOutsideMoneta] when the payment was confirmed after its checkout ended (AF-06): nothing started, and
/// the seller returns the money to the customer outside Moneta.
final class ManualPixAnswered extends ManualPixAnswer {
  const ManualPixAnswered({this.returnOutsideMoneta = false});

  final bool returnOutsideMoneta;
}

/// AF-04, AF-05: someone answered it first, it changed meanwhile, or it is no longer there. Nothing changed.
final class ManualPixAlreadyAnswered extends ManualPixAnswer {
  const ManualPixAlreadyAnswered();
}

/// AF-03, AF-07: the member may not answer it, as a Viewer or while the seller is suspended. Nothing changed.
final class ManualPixAnswerForbidden extends ManualPixAnswer {
  const ManualPixAnswerForbidden();
}

final class ManualPixAnswerUnavailable extends ManualPixAnswer {
  const ManualPixAnswerUnavailable();
}

/// `/api/sellers/{sellerId}/manual-pix-payments` (UC-24).
abstract interface class ManualPixPaymentsRepository {
  Future<ManualPixPayments> list(String sellerId);

  /// Steps 6 and 7: the member found the money in the seller's bank account.
  Future<ManualPixAnswer> confirm(String sellerId, String paymentId);

  /// AF-02: the member did not find the money.
  Future<ManualPixAnswer> reject(String sellerId, String paymentId);
}
