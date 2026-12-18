import '../app/l10n/app_localizations.dart';
import 'dates.dart';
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

/// Who asked for a change (UC-28): the customer, in the customer area, or an Owner or Admin, in the seller area.
enum PlanChangeAudience { customer, seller }

/// Why a change was refused, as [audience] reads it: the customer of their own card, a member of the customer's.
String planChangeProblemText(
  AppLocalizations l10n,
  ChangeProblem problem, [
  PlanChangeAudience audience = PlanChangeAudience.customer,
]) {
  final seller = audience == PlanChangeAudience.seller;
  return switch (problem) {
    ChangeProblem.declined =>
      seller ? l10n.sellerChangeDeclined : l10n.customerChangeDeclined,
    ChangeProblem.noCard =>
      seller ? l10n.sellerChangeNoCard : l10n.customerChangeNoCard,
    ChangeProblem.quantity => l10n.customerChangeQuantity,
    ChangeProblem.priceUnavailable => l10n.customerChangePriceUnavailable,
    ChangeProblem.closed =>
      seller ? l10n.sellerChangeClosed : l10n.customerChangeClosed,
    ChangeProblem.waiting => l10n.customerChangeStillWaiting,
    ChangeProblem.couponUnknown => l10n.changeCouponUnknown,
    ChangeProblem.couponArchived => l10n.changeCouponArchived,
    ChangeProblem.couponExpired => l10n.changeCouponExpired,
    ChangeProblem.couponUsedUp => l10n.changeCouponUsedUp,
    ChangeProblem.couponNotForProduct => l10n.changeCouponNotForProduct,
    ChangeProblem.couponCurrency => l10n.changeCouponCurrency,
    ChangeProblem.couponRequired => l10n.changeCouponRequired,
    ChangeProblem.nothingToChange => l10n.changeNothing,
  };
}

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

/// What became of a member's change, paid in [currency], as the seller area says it: the price or seats, then the
/// coupon asked with them. Only a change the API took is said here; a refusal stays in the dialog.
String sellerPlanChangeMessage(
  AppLocalizations l10n,
  String locale,
  ChangeTaken outcome,
  String currency,
) {
  final plan = switch (outcome) {
    ChangeApplied(:final charged?) when charged > 0 => l10n.sellerChangeCharged(
      formatMoney(charged, currency, locale),
    ),
    ChangeApplied() => l10n.sellerChangeApplied,
    ChangeScheduled(:final at?) => l10n.sellerChangeScheduled(
      formatDate(at, locale),
    ),
    ChangeScheduled() => l10n.sellerChangeScheduledUndated,
    ChangeKept() => l10n.sellerChangeKept,
    ChangeWaiting() => l10n.sellerChangeWaiting,
    CouponChanged() => null,
  };
  final coupon = switch (outcome.coupon) {
    CouponChange.set => l10n.sellerCouponSet,
    CouponChange.removed => l10n.sellerCouponRemoved,
    null => null,
  };
  return [?plan, ?coupon].join(' ');
}
