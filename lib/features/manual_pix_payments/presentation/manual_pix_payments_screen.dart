import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../../../shared/money.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/notice.dart';
import '../data/api_manual_pix_payments_repository.dart';
import '../domain/manual_pix_payments.dart';

/// The seller's manual Pix payments waiting for an answer, as the page reads them when it opens (UC-24 step 6).
final manualPixPaymentsProvider = FutureProvider.autoDispose
    .family<ManualPixPayments, String>(
      (ref, sellerId) =>
          ref.watch(manualPixPaymentsRepositoryProvider).list(sellerId),
    );

/// Whether [membership] may confirm or reject manual Pix payments: an Owner or Admin of an active seller (BR-05,
/// FR-PL-14).
bool canAnswerManualPixPayments(SellerMembership? membership) =>
    membership != null &&
    membership.active &&
    (membership.role == SellerRole.owner ||
        membership.role == SellerRole.admin);

/// UC-24 steps 6 and 7: every member sees the manual Pix payments waiting; an Owner or Admin of an active seller
/// confirms the ones whose money arrived in the seller's bank account and rejects the others (AF-02, AF-03, AF-07).
class ManualPixPaymentsScreen extends ConsumerStatefulWidget {
  const ManualPixPaymentsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<ManualPixPaymentsScreen> createState() =>
      _ManualPixPaymentsScreenState();
}

class _ManualPixPaymentsScreenState
    extends ConsumerState<ManualPixPaymentsScreen> {
  /// The payment being answered, so its buttons wait.
  String? _answering;

  /// AF-06: what the last confirmation left the seller to do, shown until the page is left.
  String? _toReturn;

  String _customer(AppLocalizations l10n, ManualPixPayment payment) =>
      payment.customerEmail ??
      payment.customerName ??
      l10n.manualPixPaymentCustomerUnknown;

  Future<bool> _ask({
    required String title,
    required String body,
    required String action,
    required String confirmKey,
  }) async =>
      await showBifrostDialog<bool>(
        context: context,
        size: BifrostDialogSize.confirmation,
        title: title,
        content: (context) => Text(body),
        actions: (context) => [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            key: Key(confirmKey),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ) ??
      false;

  Future<void> _answer(
    ManualPixPayment payment, {
    required bool confirm,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context).toString();
    final amount = formatMoney(payment.amount, payment.currency, locale);
    final asked = await _ask(
      title: confirm
          ? l10n.manualPixPaymentConfirmTitle
          : l10n.manualPixPaymentRejectTitle,
      body: !confirm
          ? l10n.manualPixPaymentRejectBody(amount, payment.reference)
          : payment.checkoutEnded
          ? l10n.manualPixPaymentConfirmEndedBody(amount)
          : l10n.manualPixPaymentConfirmBody(amount, payment.reference),
      action: confirm
          ? l10n.manualPixPaymentConfirm
          : l10n.manualPixPaymentReject,
      confirmKey: confirm ? 'manual-pix-confirm-yes' : 'manual-pix-reject-yes',
    );
    if (!asked || !mounted) {
      return;
    }

    setState(() => _answering = payment.id);
    final repository = ref.read(manualPixPaymentsRepositoryProvider);
    final answer = confirm
        ? await repository.confirm(widget.sellerId, payment.id)
        : await repository.reject(widget.sellerId, payment.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _answering = null;
      if (answer case ManualPixAnswered(returnOutsideMoneta: true)) {
        _toReturn = l10n.manualPixPaymentReturn(
          amount,
          _customer(l10n, payment),
        );
      }
    });

    // Whatever was answered, the list is read again: the payment left it, or someone else answered it first.
    if (answer is! ManualPixAnswerUnavailable) {
      ref.invalidate(manualPixPaymentsProvider(widget.sellerId));
    }
    if (answer is ManualPixAnswerForbidden) {
      ref.invalidate(mySellersProvider);
    }
    final message = switch (answer) {
      // AF-06 is said by the notice, which stays.
      ManualPixAnswered(returnOutsideMoneta: true) => null,
      ManualPixAnswered() =>
        confirm
            ? l10n.manualPixPaymentConfirmed
            : l10n.manualPixPaymentRejected,
      ManualPixAlreadyAnswered() => l10n.manualPixPaymentAlreadyAnswered,
      ManualPixAnswerForbidden() => l10n.manualPixPaymentForbidden,
      ManualPixAnswerUnavailable() => l10n.requestUnavailable,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == widget.sellerId).firstOrNull,
      _ => null,
    };
    final canAnswer = canAnswerManualPixPayments(membership);
    final payments = ref.watch(manualPixPaymentsProvider(widget.sellerId));

    return ResponsivePage(
      title: l10n.manualPixPaymentsTitle,
      subtitle: membership?.name,
      width: PageWidth.list,
      children: [
        Text(l10n.manualPixPaymentsIntro),
        if (membership != null && !membership.active) ...[
          const SizedBox(height: 12),
          Notice(message: l10n.sellerSuspendedReadOnly),
        ] else if (membership != null && !canAnswer) ...[
          const SizedBox(height: 8),
          Text(l10n.manualPixPaymentsReadOnly),
        ],
        if (_toReturn case final message?) ...[
          const SizedBox(height: 12),
          Notice(
            key: const Key('manual-pix-return'),
            message: message,
            tone: BifrostTone.warning,
          ),
        ],
        const SizedBox(height: 16),
        switch (payments) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.payments.isEmpty) Text(l10n.manualPixPaymentsEmpty),
              for (final (index, payment) in value.payments.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  key: Key('manual-pix-payment-${payment.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.manualPixPaymentSummary(
                            _customer(l10n, payment),
                            formatMoney(
                              payment.amount,
                              payment.currency,
                              locale,
                            ),
                          ),
                          style: text.titleMedium,
                        ),
                        const SizedBox(height: BifrostSpace.s4),
                        // The reference is what the member looks for in the bank statement: it can be selected.
                        SelectableText(
                          l10n.manualPixPaymentReference(payment.reference),
                        ),
                        if (payment.productName case final product?)
                          Text(l10n.manualPixPaymentProduct(product)),
                        Text(
                          l10n.manualPixPaymentWaitingSince(
                            formatDateTime(payment.createdAt, locale),
                          ),
                        ),
                        if (payment.checkoutEnded) ...[
                          const SizedBox(height: 8),
                          Notice(
                            key: Key('manual-pix-ended-${payment.id}'),
                            message: l10n.manualPixPaymentCheckoutEnded,
                            tone: BifrostTone.warning,
                          ),
                        ],
                        if (canAnswer) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: BifrostSpace.s8,
                            runSpacing: BifrostSpace.s8,
                            children: [
                              FilledButton(
                                key: Key('manual-pix-confirm-${payment.id}'),
                                onPressed: _answering == null
                                    ? () => _answer(payment, confirm: true)
                                    : null,
                                child: Text(l10n.manualPixPaymentConfirm),
                              ),
                              OutlinedButton(
                                key: Key('manual-pix-reject-${payment.id}'),
                                onPressed: _answering == null
                                    ? () => _answer(payment, confirm: false)
                                    : null,
                                child: Text(l10n.manualPixPaymentReject),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (value.more) ...[
                const SizedBox(height: 8),
                Text(l10n.manualPixPaymentsMore),
              ],
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}
