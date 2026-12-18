/// A change of a subscription's price or seats (UC-28), asked from the customer area or the seller area.
library;

/// UC-28 step 1: a price a subscription may move to, in its currency.
class PriceOption {
  const PriceOption({
    required this.id,
    required this.productName,
    required this.interval,
    required this.amount,
    required this.currency,
    required this.perSeat,
    required this.current,
  });

  final String id;
  final String productName;

  /// `Monthly` or `Yearly`.
  final String interval;

  /// In minor units.
  final int amount;
  final String currency;
  final bool perSeat;

  /// The subscription's own price.
  final bool current;
}

/// The change a subscription takes at its next renewal (step 5).
class ScheduledChange {
  const ScheduledChange({
    required this.productName,
    required this.unitAmount,
    required this.interval,
    required this.quantity,
    required this.at,
  });

  final String productName;
  final int? unitAmount;
  final String? interval;
  final int quantity;
  final DateTime at;
}

/// What became of a change of price or seats (UC-28 steps 3 to 6).
sealed class PlanChangeOutcome {
  const PlanChangeOutcome();
}

/// The change applies now; [charged] is what the card paid for it, if anything.
final class ChangeApplied extends PlanChangeOutcome {
  const ChangeApplied(this.charged);

  final int? charged;
}

/// A decrease, waiting for the next renewal (step 5).
final class ChangeScheduled extends PlanChangeOutcome {
  const ChangeScheduled();
}

/// The current terms again: nothing is scheduled any more.
final class ChangeKept extends PlanChangeOutcome {
  const ChangeKept();
}

/// The card's payment awaits confirmation; the change applies once it is.
final class ChangeWaiting extends PlanChangeOutcome {
  const ChangeWaiting();
}

/// The API refused the change; nothing changed.
final class ChangeRefused extends PlanChangeOutcome {
  const ChangeRefused(this.problem);

  final ChangeProblem problem;
}

/// The API could not be reached or answered something unexpected.
final class ChangeUnavailable extends PlanChangeOutcome {
  const ChangeUnavailable();
}

/// Why a change was refused.
enum ChangeProblem {
  /// AF-05: the card was declined.
  declined,

  /// AF-05: no card to charge.
  noCard,

  /// AF-02.
  quantity,

  /// AF-01.
  priceUnavailable,

  /// AF-10: suspended or canceled.
  closed,

  /// A previous change still awaits its payment.
  waiting,
}
