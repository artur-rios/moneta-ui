import 'package:moneta_api_client/api.dart' as api;

import 'api.dart';
import 'cancellation.dart';

/// moneta-api's `SubscriptionChangeMessages` that a cancellation, or its undoing, is refused with and the UI tells
/// apart (UC-29).
const _problems = <String, CancellationProblem>{
  'This subscription is canceled and cannot be changed; the customer buys again through a new checkout.':
      CancellationProblem.alreadyCanceled,
  'This subscription has no cancellation to undo, or its period has already ended.':
      CancellationProblem.nothingToUndo,
  'A payment of this subscription is being confirmed. Try again in a few minutes.':
      CancellationProblem.settling,
};

/// UC-29 steps 1 to 3, by [cancel]: the customer area's call or the seller area's, which answer alike.
Future<CancellationOutcome> askCancellation(
  Future<api.SubscriptionChangeCommandOutputDataOutput$Response> Function()
  cancel,
) => _asking(() async {
  final view = (await cancel()).data?.subscription;
  return switch ((view?.state?.toJson(), view?.currentPeriodEnd)) {
    (final state, final end?) when state != 'Canceled' => CancelScheduled(end),
    _ => const CanceledNow(),
  };
});

/// UC-29 step 5, by [undo].
Future<CancellationOutcome> askUndoCancellation(
  Future<Object?> Function() undo,
) => _asking(() async {
  await undo();
  return const CancellationUndone();
});

Future<CancellationOutcome> _asking(
  Future<CancellationOutcome> Function() ask,
) async {
  try {
    return await ask();
  } on Object catch (error) {
    final failure = ApiFailure.from(error);
    for (final message in failure.errors) {
      if (_problems[message] case final problem?) {
        return CancellationRefused(problem);
      }
    }
    return failure.errors.isEmpty || failure.status >= 500
        ? const CancellationUnavailable()
        : CancellationDenied(failure.errors.join('\n'));
  }
}
