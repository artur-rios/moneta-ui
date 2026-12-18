import '../app/l10n/app_localizations.dart';
import 'cancellation.dart';
import 'dates.dart';

/// Who asked for a cancellation (UC-29): the customer, in the customer area, or an Owner or Admin, in the seller area.
enum CancellationAudience { customer, seller }

/// What became of a cancellation, or of undoing one, as [audience] reads it in [locale]. The customer is told of
/// their own subscription, and gets no refusal's reason they could not act on; a member is told the API's reason.
String cancellationMessage(
  AppLocalizations l10n,
  String locale,
  CancellationOutcome outcome,
  CancellationAudience audience,
) {
  final seller = audience == CancellationAudience.seller;
  return switch (outcome) {
    CancelScheduled(:final endsAt) =>
      seller
          ? l10n.sellerCanceledAtPeriodEnd(formatDate(endsAt, locale))
          : l10n.customerCanceledAtPeriodEnd(formatDate(endsAt, locale)),
    CanceledNow() => seller ? l10n.sellerCanceledNow : l10n.customerCanceledNow,
    CancellationUndone() =>
      seller ? l10n.sellerCancellationUndone : l10n.customerCancellationUndone,
    CancellationRefused(problem: CancellationProblem.alreadyCanceled) =>
      l10n.customerCancelAlreadyCanceled,
    CancellationRefused(problem: CancellationProblem.nothingToUndo) =>
      l10n.customerCancelNothingToUndo,
    CancellationRefused(problem: CancellationProblem.settling) =>
      l10n.customerCancelSettling,
    CancellationDenied(:final message) =>
      seller ? message : l10n.customerCancelUnavailable,
    CancellationUnavailable() => l10n.customerCancelUnavailable,
  };
}
