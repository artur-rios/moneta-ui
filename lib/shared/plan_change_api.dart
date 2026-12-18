import 'package:moneta_api_client/api.dart' as api;

import 'api.dart';
import 'plan_change.dart';

/// moneta-api's `SubscriptionChangeMessages` that answer a change taken (UC-28); any other success applies it now.
const _outcomes = <String, PlanChangeOutcome>{
  'The change is scheduled for the next renewal.': ChangeScheduled(),
  'The subscription keeps its terms, and no change is scheduled.': ChangeKept(),
  'The change applies once its payment is confirmed.': ChangeWaiting(),
};

/// moneta-api's `SubscriptionChangeMessages` that refuse a change, and the UI tells apart.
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
};

/// UC-28 steps 1 to 6, by [change]: the customer area's call or the seller area's, which answer alike.
Future<PlanChangeOutcome> askPlanChange(
  Future<api.SubscriptionChangeCommandOutputDataOutput$Response> Function()
  change,
) async {
  try {
    final answer = await change();
    for (final message in answer.messages ?? const <String>[]) {
      if (_outcomes[message] case final outcome?) {
        return outcome;
      }
    }
    return ChangeApplied(answer.data?.bill?.total);
  } on Object catch (error) {
    for (final message in ApiFailure.from(error).errors) {
      if (_problems[message] case final problem?) {
        return ChangeRefused(problem);
      }
    }
    return const ChangeUnavailable();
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
