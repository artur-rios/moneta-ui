import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/billing_states.dart';
import '../../../shared/cancellation.dart';
import '../../../shared/cancellation_messages.dart';
import '../../../shared/dates.dart';
import '../../../shared/money.dart';
import '../../../shared/plan_change.dart';
import '../../../shared/plan_change_messages.dart';
import '../../../shared/save_file.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/flush.dart';
import '../../../shared/widgets/state_heading.dart';
import '../data/api_customers_repository.dart';
import '../domain/customers.dart';
import 'seller_cancel_subscription_dialog.dart';
import 'seller_change_plan_dialog.dart';

/// A customer's page (UC-40 step 3).
final customerPageProvider = FutureProvider.autoDispose
    .family<CustomerPage, ({String sellerId, String customerId})>(
      (ref, ids) => ref
          .watch(customersRepositoryProvider)
          .customer(ids.sellerId, ids.customerId),
    );

/// Whether [membership] may change and cancel subscriptions, refund payments and export customers: an Owner or Admin
/// of an active seller.
bool canActOnCustomers(SellerMembership? membership) =>
    membership != null &&
    membership.active &&
    (membership.role == SellerRole.owner ||
        membership.role == SellerRole.admin);

/// UC-40 step 3: a customer's details, subscriptions, and bills with their payments and refunds. An Owner or Admin
/// changes a subscription's plan, seats or coupon from here (UC-28), cancels it or undoes its cancellation (UC-29),
/// refunds a payment (UC-34), and exports the customer's data on their request (step 4).
class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({
    required this.sellerId,
    required this.customerId,
    super.key,
  });

  final String sellerId;
  final String customerId;

  ({String sellerId, String customerId}) get _ids =>
      (sellerId: sellerId, customerId: customerId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canAct = canActOnCustomers(membership);
    final loaded = ref.watch(customerPageProvider(_ids));

    return ResponsivePage(
      title: switch (loaded) {
        AsyncData(value: final page) =>
          page.customer.name ?? page.customer.email ?? l10n.customerErased,
        _ => null,
      },
      subtitle: switch (loaded) {
        AsyncData(value: final page) => [
          ?page.customer.email,
          page.customer.billingCountry,
          ?page.taxNumber,
          if (page.customer.reference case final reference?)
            l10n.customerReference(reference),
        ].join(' · '),
        _ => null,
      },
      children: [
        switch (loaded) {
          AsyncData(value: final page) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (page.customer.deletedAt case final deletedAt?) ...[
                Text(
                  l10n.customerErasedOn(formatDate(deletedAt, locale)),
                  key: const Key('customer-erased'),
                ),
                const SizedBox(height: 8),
              ],
              if (canAct) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('customer-export'),
                        icon: const Icon(Icons.download),
                        onPressed: () => unawaited(_export(context, ref)),
                        label: Text(l10n.customerExport),
                      ),
                      if (page.customer.deletedAt == null)
                        OutlinedButton.icon(
                          key: const Key('customer-erase'),
                          icon: const Icon(Icons.delete_forever),
                          onPressed: () => unawaited(_erase(context, ref)),
                          label: Text(l10n.customerErase),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: BifrostSpace.s24),
              Text(l10n.customerSubscriptions, style: text.titleMedium),
              const SizedBox(height: BifrostSpace.s8),
              if (page.subscriptions.isEmpty)
                Text(l10n.customerNoSubscriptions),
              for (final (index, subscription)
                  in page.subscriptions.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                _SubscriptionCard(
                  subscription: subscription,
                  canAct: canAct,
                  onChange: () =>
                      unawaited(_change(context, ref, subscription)),
                  onCancel: () =>
                      unawaited(_cancel(context, ref, subscription)),
                  onUndo: () => unawaited(_undo(context, ref, subscription)),
                ),
              ],
              const SizedBox(height: BifrostSpace.s24),
              Text(l10n.customerBills, style: text.titleMedium),
              const SizedBox(height: BifrostSpace.s8),
              if (page.bills.isEmpty) Text(l10n.customerNoBills),
              for (final (index, bill) in page.bills.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  key: Key('customer-page-bill-${bill.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StateHeading(
                          text: formatMoney(bill.total, bill.currency, locale),
                          state: billStateLabel(l10n, bill.state),
                          tone: billStateTone(bill.state),
                          style: text.titleSmall,
                        ),
                        const SizedBox(height: BifrostSpace.s4),
                        Text(
                          l10n.customerAreaBillDue(
                            formatDate(bill.dueAt, locale),
                          ),
                        ),
                        for (final payment in bill.payments) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  [
                                    formatDate(payment.createdAt, locale),
                                    formatMoney(
                                      payment.amount,
                                      bill.currency,
                                      locale,
                                    ),
                                    if (payment.cardLast4 case final last4?)
                                      '•••• $last4',
                                    paymentStateLabel(l10n, payment.state),
                                  ].join(' · '),
                                ),
                              ),
                              if (canAct &&
                                  payment.refundable > 0 &&
                                  !payment.refundPending)
                                TextButton(
                                  key: Key('refund-${payment.id}'),
                                  onPressed: () => unawaited(
                                    _refund(context, ref, bill, payment),
                                  ),
                                  child: Text(l10n.refundPayment),
                                ),
                            ],
                          ),
                          for (final refund in payment.refunds)
                            Text(
                              [
                                formatDate(refund.createdAt, locale),
                                l10n.customerAreaRefund(
                                  formatMoney(
                                    refund.amount,
                                    bill.currency,
                                    locale,
                                  ),
                                ),
                                refundStateLabel(l10n, refund.state),
                              ].join(' · '),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  /// UC-41: on the customer's request, their personal data is deleted after the member confirms it.
  Future<void> _erase(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.customerEraseTitle),
        content: Text(l10n.customerEraseBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(MaterialLocalizations.of(dialog).cancelButtonLabel),
          ),
          FilledButton(
            key: const Key('customer-erase-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.customerErase),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final refused = await ref
        .read(customersRepositoryProvider)
        .erase(sellerId, customerId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (refused) {
          null => l10n.customerErasedDone,
          '' => l10n.requestUnavailable,
          final message => message,
        }),
      ),
    );
    ref.invalidate(customerPageProvider(_ids));
  }

  /// Step 4 (FR-CU-05): the customer's data, downloaded as one JSON file to hand them.
  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final save = ref.read(saveFileProvider);
    final json = await ref
        .read(customersRepositoryProvider)
        .export(sellerId, customerId);
    if (json == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.requestUnavailable)));
      return;
    }
    await save('customer-$customerId.json', json, 'application/json');
    messenger.showSnackBar(SnackBar(content: Text(l10n.customerExported)));
  }

  /// UC-28: the member picks the terms in the dialog, which asks the API; what it took is said, and the page read
  /// again.
  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    CustomerPageSubscription subscription,
  ) async {
    final outcome = await showDialog<ChangeTaken>(
      context: context,
      builder: (_) => SellerChangePlanDialog(
        sellerId: sellerId,
        subscription: subscription,
      ),
    );
    if (outcome == null || !context.mounted) {
      return;
    }
    final message = sellerPlanChangeMessage(
      AppLocalizations.of(context),
      Localizations.localeOf(context).toString(),
      outcome,
      subscription.currency,
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    ref.invalidate(customerPageProvider(_ids));
  }

  /// UC-29: the member chooses when, the API is asked, and the answer is said.
  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    CustomerPageSubscription subscription,
  ) async {
    final immediately = await showDialog<bool>(
      context: context,
      builder: (_) =>
          SellerCancelSubscriptionDialog(subscription: subscription),
    );
    if (immediately == null || !context.mounted) {
      return;
    }
    final outcome = await ref
        .read(customersRepositoryProvider)
        .cancelSubscription(
          sellerId,
          subscription.id,
          immediately: immediately,
        );
    if (context.mounted) {
      _said(context, ref, outcome);
    }
  }

  /// UC-29 step 5.
  Future<void> _undo(
    BuildContext context,
    WidgetRef ref,
    CustomerPageSubscription subscription,
  ) async {
    final outcome = await ref
        .read(customersRepositoryProvider)
        .undoCancellation(sellerId, subscription.id);
    if (context.mounted) {
      _said(context, ref, outcome);
    }
  }

  /// What became of a cancellation, then the page read again.
  void _said(BuildContext context, WidgetRef ref, CancellationOutcome outcome) {
    final message = cancellationMessage(
      AppLocalizations.of(context),
      Localizations.localeOf(context).toString(),
      outcome,
      CancellationAudience.seller,
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    ref.invalidate(customerPageProvider(_ids));
  }

  /// UC-34: refunds the payment, in full or in part, after the member confirms the amount.
  Future<void> _refund(
    BuildContext context,
    WidgetRef ref,
    CustomerPageBill bill,
    CustomerPagePayment payment,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => RefundDialog(currency: bill.currency, payment: payment),
    );
    if (amount == null) {
      return;
    }
    final outcome = await ref
        .read(customersRepositoryProvider)
        .refund(
          sellerId,
          payment.id,
          amount: amount == payment.refundable ? null : amount,
        );
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (outcome) {
          RefundDone() => l10n.refundDone,
          RefundProcessing() => l10n.refundProcessing,
          RefundRefused(:final message) => message,
          RefundUnavailable() => l10n.refundUnavailable,
        }),
      ),
    );
    ref.invalidate(customerPageProvider(_ids));
  }
}

/// A subscription on the customer's page: its state, its terms and coupon, the change scheduled for its renewal, when
/// its period ends or when it is canceled, and its identifier to copy. An Owner or Admin changes its plan, seats or
/// coupon (UC-28), cancels it, or undoes its cancellation (UC-29), from here.
class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({
    required this.subscription,
    required this.canAct,
    required this.onChange,
    required this.onCancel,
    required this.onUndo,
  });

  final CustomerPageSubscription subscription;
  final bool canAct;
  final VoidCallback onChange;
  final VoidCallback onCancel;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final s = subscription;

    return Card(
      key: Key('customer-subscription-${s.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StateHeading(
              text: s.productName,
              state: subscriptionStateLabel(l10n, s.state),
              tone: subscriptionStateTone(s.state),
              style: text.titleSmall,
            ),
            const SizedBox(height: BifrostSpace.s4),
            if (s.unitAmount != null || s.couponCode != null)
              Text(
                [
                  if (s.unitAmount != null)
                    planTerms(
                      l10n,
                      locale,
                      unitAmount: s.unitAmount,
                      currency: s.currency,
                      interval: s.interval,
                      perSeat: s.perSeat,
                      quantity: s.quantity,
                    ),
                  if (s.couponCode case final code?)
                    l10n.customerAreaCoupon(code),
                ].join(' · '),
              ),
            if (s.scheduledChange case final change?)
              Text(
                l10n.customerAreaScheduled(
                  formatDate(change.at, locale),
                  '${change.productName}, ${planTerms(l10n, locale, unitAmount: change.unitAmount, currency: s.currency, interval: change.interval, perSeat: s.perSeat, quantity: change.quantity)}',
                ),
                key: Key('subscription-scheduled-${s.id}'),
              ),
            if ((s.cancelable, s.currentPeriodEnd) case (true, final end?))
              Text(
                s.cancellationPending
                    ? l10n.sellerSubscriptionCancelsOn(formatDate(end, locale))
                    : l10n.sellerSubscriptionPeriodEnds(
                        formatDate(end, locale),
                      ),
              ),
            Row(
              children: [
                Flexible(
                  child: SelectableText(l10n.sellerSubscriptionId(s.id)),
                ),
                IconButton(
                  key: Key('subscription-copy-id-${s.id}'),
                  tooltip: l10n.copy,
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(context);
                    unawaited(
                      Clipboard.setData(ClipboardData(text: s.id)).then(
                        (_) => messenger.showSnackBar(
                          SnackBar(
                            content: Text(l10n.sellerSubscriptionIdCopied),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            if (canAct && s.cancelable)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Flush(
                  end: true,
                  child: Wrap(
                    spacing: 8,
                    // Each line of actions at the card's end when they wrap, as they sit on one.
                    alignment: WrapAlignment.end,
                    children: [
                      if (s.changeable)
                        TextButton(
                          key: Key('subscription-change-${s.id}'),
                          onPressed: onChange,
                          child: Text(l10n.customerChangePlan),
                        ),
                      if (s.cancellationPending)
                        TextButton(
                          key: Key('subscription-uncancel-${s.id}'),
                          onPressed: onUndo,
                          child: Text(l10n.customerUndoCancellation),
                        ),
                      TextButton(
                        key: Key('subscription-cancel-${s.id}'),
                        onPressed: onCancel,
                        child: Text(l10n.customerCancelSubscription),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// UC-34 step 2: how much of the payment to refund, whatever remains by default.
class RefundDialog extends StatefulWidget {
  const RefundDialog({
    required this.currency,
    required this.payment,
    super.key,
  });

  final String currency;
  final CustomerPagePayment payment;

  @override
  State<RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends State<RefundDialog> {
  late final _field = TextEditingController(
    text: _decimal(widget.payment.refundable),
  );
  String? _error;

  /// Two decimal places: every currency Moneta sells in (BRL, USD) has them.
  static String _decimal(int minor) =>
      '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';

  static int? _minor(String text) {
    final match = RegExp(r'^(\d+)(?:[.,](\d{1,2}))?$').firstMatch(text.trim());
    if (match == null) {
      return null;
    }
    final cents = (match.group(2) ?? '').padRight(2, '0');
    return int.parse(match.group(1)!) * 100 + int.parse(cents);
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _confirm() {
    final l10n = AppLocalizations.of(context);
    final amount = _minor(_field.text);
    if (amount == null || amount <= 0 || amount > widget.payment.refundable) {
      setState(() => _error = l10n.refundAmountInvalid);
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return AlertDialog(
      title: Text(l10n.refundPayment),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.refundRemaining(
              formatMoney(widget.payment.refundable, widget.currency, locale),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('refund-amount'),
            controller: _field,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.refundAmount(widget.currency),
              errorText: _error,
            ),
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('refund-confirm'),
          onPressed: _confirm,
          child: Text(l10n.refundPayment),
        ),
      ],
    );
  }
}
