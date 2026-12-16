/// What paying an overdue bill with a saved card came to (UC-30).
sealed class SavedCardPayment {
  const SavedCardPayment();
}

/// Step 6: the bill is paid, and its subscription active again.
class SavedCardPaid extends SavedCardPayment {
  const SavedCardPaid();
}

/// The company has not settled the payment yet.
class SavedCardWaiting extends SavedCardPayment {
  const SavedCardWaiting();
}

/// The API refused, and the bill stays open.
class SavedCardRefused extends SavedCardPayment {
  const SavedCardRefused(this.problem);

  final SavedCardProblem problem;
}

/// The API could not be reached, or answered something unexpected.
class SavedCardUnavailable extends SavedCardPayment {
  const SavedCardUnavailable();
}

enum SavedCardProblem {
  /// AF-03: the card was declined.
  declined,

  /// The card's bank asks for a step only typing the card can take.
  needsDetails,

  /// A payment of the bill is being confirmed.
  settling,

  /// The bill is paid, void or not overdue.
  notPayable,
}
