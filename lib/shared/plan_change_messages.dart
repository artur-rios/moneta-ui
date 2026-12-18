import '../app/l10n/app_localizations.dart';
import 'money.dart';
import 'plan_change.dart';

/// A price as the checkout writes it, `R$ 10,00 a month`, then its seats when per seat.
String planTerms(
  AppLocalizations l10n,
  String locale, {
  required int? unitAmount,
  required String currency,
  required String? interval,
  required bool perSeat,
  required int quantity,
}) {
  final amount = unitAmount == null
      ? ''
      : formatMoney(unitAmount, currency, locale);
  final price = switch (interval) {
    'Monthly' => l10n.checkoutMonthly(amount),
    'Yearly' => l10n.checkoutYearly(amount),
    _ => amount,
  };
  return [
    price,
    if (perSeat || quantity > 1) l10n.customerAreaSeats(quantity),
  ].join(' · ');
}

/// A price to choose in a change of plan: `Pro, R$ 10,00 a month`, marked when it is the subscription's own.
String priceOptionText(
  AppLocalizations l10n,
  String locale,
  PriceOption price,
) {
  final amount = formatMoney(price.amount, price.currency, locale);
  final terms =
      '${price.productName}, ${price.interval == 'Yearly' ? l10n.checkoutYearly(amount) : l10n.checkoutMonthly(amount)}';
  return price.current ? l10n.customerChangeCurrent(terms) : terms;
}

/// Why the customer's change was refused, as the customer area says it.
String planChangeProblemText(AppLocalizations l10n, ChangeProblem problem) =>
    switch (problem) {
      ChangeProblem.declined => l10n.customerChangeDeclined,
      ChangeProblem.noCard => l10n.customerChangeNoCard,
      ChangeProblem.quantity => l10n.customerChangeQuantity,
      ChangeProblem.priceUnavailable => l10n.customerChangePriceUnavailable,
      ChangeProblem.closed => l10n.customerChangeClosed,
      ChangeProblem.waiting => l10n.customerChangeStillWaiting,
    };

/// What became of the customer's change, paid in [currency], as the customer area says it.
String planChangeMessage(
  AppLocalizations l10n,
  String locale,
  PlanChangeOutcome outcome,
  String currency,
) => switch (outcome) {
  ChangeApplied(:final charged?) when charged > 0 => l10n.customerChangeCharged(
    formatMoney(charged, currency, locale),
  ),
  ChangeScheduled() => l10n.customerChangeScheduled,
  ChangeKept() => l10n.customerChangeKept,
  ChangeWaiting() => l10n.customerChangeWaiting,
  _ => l10n.customerChangeApplied,
};
