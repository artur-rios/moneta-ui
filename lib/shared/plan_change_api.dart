import 'package:moneta_api_client/api.dart' as api;

import 'api.dart';
import 'plan_change.dart';

/// moneta-api's `SubscriptionChangeMessages` that answer a change of price or seats taken (UC-28); any other success
/// applies it now.
enum _Plan { scheduled, kept, waiting }

const _plans = <String, _Plan>{
  'The change is scheduled for the next renewal.': _Plan.scheduled,
  'The subscription keeps its terms, and no change is scheduled.': _Plan.kept,
  'The change applies once its payment is confirmed.': _Plan.waiting,
};

/// The messages that follow a coupon set or removed (FR-CP-07).
const _coupons = <String, CouponChange>{
  'The coupon applies from the next bill.': CouponChange.set,
  'The subscription has no coupon.': CouponChange.removed,
};

/// moneta-api's messages that refuse a change, and the UI tells apart: `SubscriptionChangeMessages`, and the coupon's
/// refusals it shares with the checkout (`CheckoutMessages`).
const _problems = <String, ChangeProblem>{
  'The card could not be charged for the change, so nothing changed. Try again, or choose another card.':
      ChangeProblem.declined,
  'The subscription has no card to charge for the change. Add one in the customer area, then try again.':
      ChangeProblem.noCard,
  'The quantity must be at least 1, and 1 on a price that is not per seat.':
      ChangeProblem.quantity,
  'This price is archived, is not a plan\'s, or has no amount in the subscription\'s currency.':
      ChangeProblem.priceUnavailable,
  'A suspended or canceled subscription cannot be changed; a suspended one is paid first.':
      ChangeProblem.closed,
  'A change is waiting for its payment to be confirmed. Try again shortly.':
      ChangeProblem.waiting,
  'This coupon code does not exist.': ChangeProblem.couponUnknown,
  'This coupon is archived.': ChangeProblem.couponArchived,
  'This coupon has expired.': ChangeProblem.couponExpired,
  'This coupon has been used up.': ChangeProblem.couponUsedUp,
  'This coupon does not apply to this product.':
      ChangeProblem.couponNotForProduct,
  'This coupon\'s amount is in another currency than the subscription\'s.':
      ChangeProblem.couponCurrency,
  'Give the coupon\'s code.': ChangeProblem.couponRequired,
  'Name a price, a quantity or both.': ChangeProblem.nothingToChange,
};

/// UC-28 steps 1 to 6, by [change]: the customer area's call or the seller area's, which answer alike. A change of
/// price or seats with a coupon is answered with both messages, the plan's first (200, or 202 while its charge is
/// confirmed).
Future<PlanChangeOutcome> askPlanChange(
  Future<api.SubscriptionChangeCommandOutputDataOutput$Response> Function()
  change,
) async {
  try {
    final answer = await change();
    final messages = answer.messages ?? const <String>[];
    final plan = messages
        .map((message) => _plans[message])
        .nonNulls
        .firstOrNull;
    final coupon = messages
        .map((message) => _coupons[message])
        .nonNulls
        .firstOrNull;
    return switch ((plan, coupon)) {
      (_Plan.scheduled, _) => ChangeScheduled(
        at: answer.data?.subscription?.currentPeriodEnd,
        coupon: coupon,
      ),
      (_Plan.kept, _) => ChangeKept(coupon: coupon),
      (_Plan.waiting, _) => ChangeWaiting(coupon: coupon),
      (null, final coupon?)
          when !messages.contains('The change applies now.') =>
        CouponChanged(coupon),
      _ => ChangeApplied(answer.data?.bill?.total, coupon: coupon),
    };
  } on Object catch (error) {
    final failure = ApiFailure.from(error);
    for (final message in failure.errors) {
      if (_problems[message] case final problem?) {
        return ChangeRefused(problem);
      }
    }
    return failure.errors.isEmpty || failure.status >= 500
        ? const ChangeUnavailable()
        : ChangeDenied(failure.errors.join('\n'));
  }
}

/// The change [view] schedules for the next renewal, if any.
ScheduledChange? scheduledChangeFrom(api.CustomerScheduledChangeView? view) =>
    switch (view) {
      final change? when change.at != null => ScheduledChange(
        productName: change.productName ?? '',
        unitAmount: change.unitAmount,
        interval: change.interval?.toJson(),
        quantity: change.quantity ?? 1,
        at: change.at!,
      ),
      _ => null,
    };
