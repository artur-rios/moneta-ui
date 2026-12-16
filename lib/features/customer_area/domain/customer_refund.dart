/// What became of a customer's refund request (UC-33).
sealed class CustomerRefundOutcome {
  const CustomerRefundOutcome();
}

/// The payment company returned the money (201).
class CustomerRefundDone extends CustomerRefundOutcome {
  const CustomerRefundDone();
}

/// The payment company is confirming it (202).
class CustomerRefundProcessing extends CustomerRefundOutcome {
  const CustomerRefundProcessing();
}

/// The API refused it, and nothing was refunded.
class CustomerRefundRefused extends CustomerRefundOutcome {
  const CustomerRefundRefused(this.problem);

  final CustomerRefundProblem problem;
}

/// The API could not be reached, or answered something unexpected.
class CustomerRefundUnavailable extends CustomerRefundOutcome {
  const CustomerRefundUnavailable();
}

enum CustomerRefundProblem {
  /// AF-01, AF-05: 7 days have passed, or it was paid outside a payment company.
  askSeller,

  /// AF-02: the payment is disputed.
  disputed,

  /// AF-03: the payment was already refunded.
  alreadyRefunded,

  /// A payment of the subscription is being confirmed.
  settling,

  /// The payment company refused or failed the refund.
  declined,
}
