import '../../checkout/domain/checkout.dart';
import 'customer_records.dart';

/// What the API answered about a card being added (UC-31): the card fields to show, the bank's step, the card once
/// saved, or a problem.
class CardSetupAnswer {
  const CardSetupAnswer({
    this.setupId,
    this.saved,
    this.cardEntry,
    this.customerAction,
    this.processing = false,
    this.problem,
  });

  final String? setupId;

  /// Step 5: the card saved.
  final CustomerMethod? saved;
  final CardEntry? cardEntry;
  final String? customerAction;

  /// The company has not confirmed the card yet.
  final bool processing;
  final CardSetupProblem? problem;
}

/// Why the API did not do what the page asked.
enum CardSetupProblem {
  /// AF-06: no subscription or card being added of the customer's.
  notFound,

  /// The subscription is canceled.
  canceled,

  /// The seller takes no card in the subscription's currency.
  cardNotOffered,

  /// AF-01: the company did not take the card; the fields come from the next account.
  cardAccountFailed,

  /// No company can show its fields.
  cardUnavailable,

  /// AF-02: the card was declined.
  declined,

  /// AF-08: a card issued in Brazil pays in reais only.
  cardCurrencyMismatch,

  /// The card is already saved.
  alreadySaved,

  /// The session ended (AF-07).
  sessionEnded,

  /// The API could not be reached.
  unreachable,
}

/// What choosing a subscription's default and backup came to (UC-31 step 6).
sealed class MethodChoice {
  const MethodChoice();
}

class MethodsChosen extends MethodChoice {
  const MethodsChosen();
}

class MethodsRefused extends MethodChoice {
  const MethodsRefused(this.problem);

  final MethodChoiceProblem problem;
}

class MethodsUnavailable extends MethodChoice {
  const MethodsUnavailable();
}

enum MethodChoiceProblem {
  /// AF-05.
  backupSameAsDefault,

  /// AF-10: a card issued in Brazil for a subscription in another currency.
  brazilianCard,

  /// The card's account takes no payments in the subscription's currency.
  currencyNotTaken,

  /// The method can no longer be charged.
  unusable,

  /// The subscription is canceled.
  canceled,
}

/// What removing a saved method came to (UC-32).
enum MethodRemoval {
  /// Step 4: removed; its subscriptions moved to their backup, or have no method.
  removed,

  /// AF-03: no saved method of the customer's has that identifier, or it was already removed.
  notFound,

  /// AF-04: the customer session has ended.
  sessionEnded,

  /// The API could not be reached, or could not save the removal.
  unavailable,
}
