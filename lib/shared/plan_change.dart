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

/// What became of the coupon in the same change (FR-CP-07): it applies from the next bill, or is gone.
enum CouponChange { set, removed }

/// What became of a change of price, seats or coupon (UC-28 steps 3 to 6).
sealed class PlanChangeOutcome {
  const PlanChangeOutcome();
}

/// A change the API took; [coupon] says what became of the coupon asked with it, if one was.
sealed class ChangeTaken extends PlanChangeOutcome {
  const ChangeTaken({this.coupon});

  final CouponChange? coupon;
}

/// The change applies now; [charged] is what the card paid for it, if anything.
final class ChangeApplied extends ChangeTaken {
  const ChangeApplied(this.charged, {super.coupon});

  final int? charged;
}

/// A decrease, waiting for the next renewal, on [at] when the API said (step 5).
final class ChangeScheduled extends ChangeTaken {
  const ChangeScheduled({this.at, super.coupon});

  final DateTime? at;
}

/// The current terms again: nothing is scheduled any more.
final class ChangeKept extends ChangeTaken {
  const ChangeKept({super.coupon});
}

/// The card's payment awaits confirmation (202); the change applies once it is.
final class ChangeWaiting extends ChangeTaken {
  const ChangeWaiting({super.coupon});
}

/// Only the coupon changed (AF-03).
final class CouponChanged extends ChangeTaken {
  const CouponChanged(CouponChange coupon) : super(coupon: coupon);
}

/// The API refused the change, for one of the reasons the UI tells apart; nothing changed.
final class ChangeRefused extends PlanChangeOutcome {
  const ChangeRefused(this.problem);

  final ChangeProblem problem;
}

/// The API refused for another reason, with its [message]: a member's role or a suspended seller (403, AF-08), or a
/// subscription or price of another seller (404, AF-07). Nothing changed.
final class ChangeDenied extends PlanChangeOutcome {
  const ChangeDenied(this.message);

  final String message;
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

  /// AF-03: no coupon of the seller has this code.
  couponUnknown,

  /// AF-03.
  couponArchived,

  /// AF-03.
  couponExpired,

  /// AF-03.
  couponUsedUp,

  /// AF-03: the coupon is for other products.
  couponNotForProduct,

  /// AF-03: the coupon's amount is in another currency.
  couponCurrency,

  /// A coupon asked without its code.
  couponRequired,

  /// Neither a price, seats nor a coupon was asked.
  nothingToChange,
}
