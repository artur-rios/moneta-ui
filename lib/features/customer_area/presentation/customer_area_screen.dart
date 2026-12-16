import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../../../shared/language.dart';
import '../../../shared/leave.dart';
import '../../../shared/money.dart';
import '../../../shared/session/customer_session.dart';
import '../../../shared/session/customer_session_controller.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/bill_payment.dart';
import '../domain/cancellation.dart';
import '../domain/card_setup.dart';
import '../domain/customer_records.dart';
import '../domain/customer_refund.dart';
import '../domain/plan_change.dart';
import 'cancel_subscription_dialog.dart';
import 'card_text.dart';
import 'change_plan_dialog.dart';
import 'choose_methods_dialog.dart';
import 'customer_details_form.dart';
import 'pay_bill_dialog.dart';
import 'receipt_dialog.dart';
import 'saved_methods_section.dart';

/// The customer area's address.
const customerAreaPath = '/customer-area';

/// UC-39 step 1: the session's customer's subscriptions, read again whenever the session changes.
final customerSubscriptionsProvider =
    FutureProvider.autoDispose<List<CustomerSubscription>>((ref) {
      ref.watch(customerSessionProvider);
      return ref.watch(customerAreaRepositoryProvider).subscriptions();
    });

/// UC-31: the session's customer's saved payment methods.
final customerMethodsProvider =
    FutureProvider.autoDispose<List<CustomerMethod>>((ref) {
      ref.watch(customerSessionProvider);
      return ref.watch(customerAreaRepositoryProvider).methods();
    });

/// UC-31: the page that adds a card for [subscriptionId].
String addCardPath(String subscriptionId) =>
    '$customerAreaPath/subscriptions/$subscriptionId/cards/new';

/// UC-39 step 2: the session's customer's bills.
final customerBillsProvider = FutureProvider.autoDispose<List<CustomerBill>>((
  ref,
) {
  ref.watch(customerSessionProvider);
  return ref.watch(customerAreaRepositoryProvider).bills();
});

/// The customer area (UC-37 step 5, UC-39): the customer's seller, a greeting, a link back to the app's return address
/// when the session link gave one (FR-CA-07), their subscriptions, bills and billing details, a language switch
/// (FR-EM-04), and signing out (FR-CA-08). Without a session, or once the API ends it (AF-01), it says the session
/// has ended.
class CustomerAreaScreen extends ConsumerWidget {
  const CustomerAreaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(customerSessionProvider);

    if (session == null) {
      return ResponsivePage(
        children: [
          Text(
            l10n.customerAreaNoSession,
            key: const Key('customer-area-no-session'),
            style: text.titleMedium,
          ),
        ],
      );
    }

    final returnUrl = Uri.tryParse(session.returnUrl ?? '');

    return ResponsivePage(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(session.sellerName, style: text.headlineSmall),
            ),
            const LanguageSwitch(),
            const SizedBox(width: 8),
            TextButton(
              key: const Key('customer-area-sign-out'),
              onPressed: () => unawaited(_signOut(ref)),
              child: Text(l10n.signOut),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(_greeting(l10n, session), style: text.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.customerAreaIntro(session.sellerName)),
        if (returnUrl != null && returnUrl.hasScheme) ...[
          const SizedBox(height: 24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('customer-area-back'),
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.customerAreaBack(session.sellerName)),
              onPressed: () => unawaited(ref.read(leaveProvider)(returnUrl)),
            ),
          ),
        ],
        const SizedBox(height: 32),
        Text(l10n.customerAreaSubscriptions, style: text.titleLarge),
        const SizedBox(height: 8),
        switch (ref.watch(customerSubscriptionsProvider)) {
          AsyncData(:final value) when value.isEmpty => Text(
            l10n.customerAreaNoSubscriptions,
          ),
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final subscription in value)
                _SubscriptionCard(subscription: subscription),
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: 32),
        Text(l10n.customerMethodsTitle, style: text.titleLarge),
        const SizedBox(height: 8),
        const SavedMethodsSection(),
        const SizedBox(height: 32),
        Text(l10n.customerAreaBills, style: text.titleLarge),
        const SizedBox(height: 8),
        switch (ref.watch(customerBillsProvider)) {
          AsyncData(:final value) when value.isEmpty => Text(
            l10n.customerAreaNoBills,
          ),
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final bill in value) _BillTile(bill: bill)],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: 32),
        Text(l10n.customerAreaDetails, style: text.titleLarge),
        const SizedBox(height: 8),
        const CustomerDetailsForm(),
      ],
    );
  }

  /// Step 5: the API ends the session, then this browser forgets it.
  static Future<void> _signOut(WidgetRef ref) async {
    await ref.read(customerAreaRepositoryProvider).signOut();
    await ref.read(customerSessionProvider.notifier).end();
  }

  static String _greeting(AppLocalizations l10n, CustomerSession session) {
    final name = session.customerName ?? session.customerEmail;
    return name == null || name.isEmpty
        ? l10n.customerAreaHello
        : l10n.customerAreaGreeting(name);
  }
}

/// The locale the formatters write in: `pt_BR` or `en`.
String _locale(BuildContext context) =>
    Localizations.localeOf(context).toString();

/// A price as the checkout writes it, `R$ 10,00 a month`, then its seats when per seat.
String _terms(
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

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({required this.subscription});

  final CustomerSubscription subscription;

  /// UC-28: the dialog's outcome, said in a snackbar, and the records read again.
  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final locale = _locale(context);
    final outcome = await showDialog<PlanChangeOutcome>(
      context: context,
      builder: (_) => ChangePlanDialog(subscription: subscription),
    );
    if (outcome == null || !context.mounted) {
      return;
    }
    ref
      ..invalidate(customerSubscriptionsProvider)
      ..invalidate(customerBillsProvider);
    final message = switch (outcome) {
      ChangeApplied(:final charged?) when charged > 0 =>
        l10n.customerChangeCharged(
          formatMoney(charged, subscription.currency, locale),
        ),
      ChangeScheduled() => l10n.customerChangeScheduled,
      ChangeKept() => l10n.customerChangeKept,
      ChangeWaiting() => l10n.customerChangeWaiting,
      _ => l10n.customerChangeApplied,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// UC-31 steps 1 to 5: the card is typed on its own page; the records are read again on the way back.
  Future<void> _addCard(BuildContext context, WidgetRef ref) async {
    await GoRouter.of(context).push(addCardPath(subscription.id));
    if (context.mounted) {
      ref
        ..invalidate(customerSubscriptionsProvider)
        ..invalidate(customerMethodsProvider);
    }
  }

  /// UC-31 step 6: the default and backup, among the saved methods.
  Future<void> _chooseMethods(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final methods = await ref.read(customerMethodsProvider.future);
    if (!context.mounted) {
      return;
    }
    final outcome = await showDialog<MethodChoice>(
      context: context,
      builder: (_) =>
          ChooseMethodsDialog(subscription: subscription, methods: methods),
    );
    if (outcome == null || !context.mounted) {
      return;
    }
    ref.invalidate(customerSubscriptionsProvider);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(methodChoiceMessage(l10n, outcome))));
  }

  /// UC-29: the customer chooses when, the API is asked, and the answer is said.
  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final immediately = await showDialog<bool>(
      context: context,
      builder: (_) => CancelSubscriptionDialog(subscription: subscription),
    );
    if (immediately == null || !context.mounted) {
      return;
    }
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .cancelSubscription(subscription.id, immediately: immediately);
    if (context.mounted) {
      _said(context, ref, outcome);
    }
  }

  /// UC-29 step 5.
  Future<void> _undo(BuildContext context, WidgetRef ref) async {
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .undoCancellation(subscription.id);
    if (context.mounted) {
      _said(context, ref, outcome);
    }
  }

  void _said(BuildContext context, WidgetRef ref, CancellationOutcome outcome) {
    final l10n = AppLocalizations.of(context);
    final locale = _locale(context);
    ref
      ..invalidate(customerSubscriptionsProvider)
      ..invalidate(customerBillsProvider);
    final message = switch (outcome) {
      CancelScheduled(:final endsAt) => l10n.customerCanceledAtPeriodEnd(
        formatDate(endsAt, locale),
      ),
      CanceledNow() => l10n.customerCanceledNow,
      CancellationUndone() => l10n.customerCancellationUndone,
      CancellationRefused(problem: CancellationProblem.alreadyCanceled) =>
        l10n.customerCancelAlreadyCanceled,
      CancellationRefused(problem: CancellationProblem.nothingToUndo) =>
        l10n.customerCancelNothingToUndo,
      CancellationRefused(problem: CancellationProblem.settling) =>
        l10n.customerCancelSettling,
      CancellationUnavailable() => l10n.customerCancelUnavailable,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = _locale(context);
    final s = subscription;
    final change = s.scheduledChange;

    return Card(
      key: Key('customer-subscription-${s.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.productName, style: text.titleMedium)),
                Chip(label: Text(_state(l10n, s.state))),
              ],
            ),
            Text(
              [
                _terms(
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
            if ((s.nextChargeAt, s.nextChargeAmount) case (
              final at?,
              final amount?,
            ))
              Text(
                l10n.customerAreaNextCharge(
                  formatDate(at, locale),
                  formatMoney(amount, s.currency, locale),
                ),
              ),
            if (change != null)
              Text(
                l10n.customerAreaScheduled(
                  formatDate(change.at, locale),
                  '${change.productName}, ${_terms(l10n, locale, unitAmount: change.unitAmount, currency: s.currency, interval: change.interval, perSeat: s.perSeat, quantity: change.quantity)}',
                ),
              ),
            if (s.defaultMethod case final method?)
              Text(l10n.customerAreaCard(cardText(l10n, method))),
            if (s.backupMethod case final method?)
              Text(l10n.customerAreaBackupCard(cardText(l10n, method))),
            if ((s.cancelAtPeriodEnd, s.currentPeriodEnd, s.state) case (
              true,
              final end?,
              != 'Canceled',
            ))
              Text(l10n.customerAreaEndsOn(formatDate(end, locale))),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                spacing: 8,
                children: [
                  if (s.state != 'Canceled') ...[
                    TextButton(
                      key: Key('customer-subscription-add-card-${s.id}'),
                      onPressed: () => unawaited(_addCard(context, ref)),
                      child: Text(l10n.customerAddCard),
                    ),
                    TextButton(
                      key: Key('customer-subscription-methods-${s.id}'),
                      onPressed: () => unawaited(_chooseMethods(context, ref)),
                      child: Text(l10n.customerChooseMethods),
                    ),
                  ],
                  if (s.state case 'Trialing' || 'Active' || 'PastDue')
                    TextButton(
                      key: Key('customer-subscription-change-${s.id}'),
                      onPressed: () => _change(context, ref),
                      child: Text(l10n.customerChangePlan),
                    ),
                  if (s.state != 'Canceled' && s.cancelAtPeriodEnd)
                    TextButton(
                      key: Key('customer-subscription-uncancel-${s.id}'),
                      onPressed: () => _undo(context, ref),
                      child: Text(l10n.customerUndoCancellation),
                    )
                  else if (s.state != 'Canceled')
                    TextButton(
                      key: Key('customer-subscription-cancel-${s.id}'),
                      onPressed: () => _cancel(context, ref),
                      child: Text(l10n.customerCancelSubscription),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _state(AppLocalizations l10n, String state) => switch (state) {
    'Trialing' => l10n.subscriptionTrialing,
    'Active' => l10n.subscriptionActive,
    'PastDue' => l10n.subscriptionPastDue,
    'Suspended' => l10n.subscriptionSuspended,
    'Canceled' => l10n.subscriptionCanceled,
    _ => state,
  };
}

class _BillTile extends ConsumerWidget {
  const _BillTile({required this.bill});

  final CustomerBill bill;

  /// The customer's saved cards, from their subscriptions, each once.
  static List<CustomerMethod> _cards(WidgetRef ref) {
    final cards = <String, CustomerMethod>{};
    for (final subscription
        in ref.read(customerSubscriptionsProvider).value ??
            const <CustomerSubscription>[]) {
      for (final method in [
        subscription.defaultMethod,
        subscription.backupMethod,
      ]) {
        if (method != null && method.kind == 'Card' && method.id.isNotEmpty) {
          cards[method.id] = method;
        }
      }
    }
    return [...cards.values];
  }

  /// UC-30: a saved card is charged here; a new card is typed on the bill's page.
  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final choice = await showDialog<BillPaymentChoice>(
      context: context,
      builder: (_) => PayBillDialog(bill: bill, cards: _cards(ref)),
    );
    if (choice == null || !context.mounted) {
      return;
    }
    if (choice case PayWithSavedCard(:final methodId)) {
      final outcome = await ref
          .read(customerAreaRepositoryProvider)
          .payBill(bill.id, methodId);
      if (!context.mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      ref
        ..invalidate(customerSubscriptionsProvider)
        ..invalidate(customerBillsProvider);
      final message = switch (outcome) {
        SavedCardPaid() => l10n.customerBillPaid,
        SavedCardWaiting() => l10n.customerBillPayWaiting,
        SavedCardRefused(problem: SavedCardProblem.declined) =>
          l10n.customerBillPayDeclined,
        SavedCardRefused(problem: SavedCardProblem.needsDetails) =>
          l10n.customerBillPayNeedsDetails,
        SavedCardRefused(problem: SavedCardProblem.settling) =>
          l10n.customerBillPaySettling,
        SavedCardRefused(problem: SavedCardProblem.notPayable) =>
          l10n.customerBillPayRefused,
        SavedCardUnavailable() => l10n.customerBillPayUnavailable,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } else {
      await GoRouter.of(context).push('/bills/${bill.id}');
      if (!context.mounted) {
        return;
      }
      ref
        ..invalidate(customerSubscriptionsProvider)
        ..invalidate(customerBillsProvider);
    }
  }

  /// UC-33: the customer confirms, and the payment is refunded in full.
  Future<void> _refund(
    BuildContext context,
    WidgetRef ref,
    CustomerPayment payment,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.customerRefundTitle),
        content: Text(l10n.customerRefundBody),
        actions: [
          TextButton(
            key: const Key('customer-refund-keep'),
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.customerRefundKeep),
          ),
          FilledButton(
            key: const Key('customer-refund-confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.customerRefundConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .refundPayment(payment.id);
    if (!context.mounted) {
      return;
    }
    ref
      ..invalidate(customerSubscriptionsProvider)
      ..invalidate(customerBillsProvider);
    final message = switch (outcome) {
      CustomerRefundDone() => l10n.customerRefundDone,
      CustomerRefundProcessing() => l10n.customerRefundProcessing,
      CustomerRefundRefused(problem: CustomerRefundProblem.askSeller) =>
        l10n.customerRefundAskSeller,
      CustomerRefundRefused(problem: CustomerRefundProblem.disputed) =>
        l10n.customerRefundDisputed,
      CustomerRefundRefused(problem: CustomerRefundProblem.alreadyRefunded) =>
        l10n.customerRefundAlready,
      CustomerRefundRefused(problem: CustomerRefundProblem.settling) =>
        l10n.customerRefundSettling,
      CustomerRefundRefused(problem: CustomerRefundProblem.declined) =>
        l10n.customerRefundDeclined,
      CustomerRefundUnavailable() => l10n.customerRefundUnavailable,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// UC-36 step 2: the bill's receipt, as of payment.
  Future<void> _openReceipt(BuildContext context, WidgetRef ref) async {
    final receipt = await ref
        .read(customerAreaRepositoryProvider)
        .receipt(bill.receiptId!);
    if (!context.mounted) {
      return;
    }
    if (receipt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).receiptUnavailable),
        ),
      );
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => ReceiptDialog(receipt: receipt),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = _locale(context);

    return Card(
      key: Key('customer-bill-${bill.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatMoney(bill.total, bill.currency, locale)} · ${_billState(l10n, bill.state)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l10n.customerAreaBillDue(formatDate(bill.dueAt, locale))),
            for (final payment in bill.payments) ...[
              Text(
                [
                  formatDate(payment.createdAt, locale),
                  if (payment.cardLast4 case final last4?)
                    '${cardBrand(payment.cardBrand)} •••• $last4'
                  else
                    payment.method,
                  _paymentState(l10n, payment.state),
                ].join(' · '),
              ),
              for (final refund in payment.refunds)
                Text(
                  [
                    formatDate(refund.createdAt, locale),
                    l10n.customerAreaRefund(
                      formatMoney(refund.amount, bill.currency, locale),
                    ),
                    _refundState(l10n, refund.state),
                  ].join(' · '),
                ),
              if (payment.refundOption == 'Automatic')
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: Key('customer-payment-refund-${payment.id}'),
                    onPressed: () => unawaited(_refund(context, ref, payment)),
                    child: Text(l10n.customerPaymentRefund),
                  ),
                )
              else if (payment.refundOption == 'AskSeller')
                Text(l10n.customerPaymentAskSeller),
            ],
            if (bill.receiptNumber case final number?
                when bill.receiptId != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: Key('customer-bill-receipt-${bill.id}'),
                  onPressed: () => unawaited(_openReceipt(context, ref)),
                  child: Text(l10n.receiptNumber(number)),
                ),
              ),
            if (bill.payable) ...[
              const SizedBox(height: 8),
              FilledButton(
                key: Key('customer-bill-pay-${bill.id}'),
                onPressed: () => unawaited(_pay(context, ref)),
                child: Text(l10n.customerBillPay),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _billState(AppLocalizations l10n, String state) =>
      switch (state) {
        'Open' => l10n.billOpen,
        'Paid' => l10n.billPaid,
        'Void' => l10n.billVoid,
        _ => state,
      };

  static String _refundState(AppLocalizations l10n, String state) =>
      switch (state) {
        'Pending' => l10n.refundPending,
        'Succeeded' => l10n.refundSucceeded,
        'Failed' => l10n.refundFailed,
        _ => state,
      };

  static String _paymentState(AppLocalizations l10n, String state) =>
      switch (state) {
        'Pending' => l10n.paymentPending,
        'Succeeded' => l10n.paymentSucceeded,
        'Failed' => l10n.paymentFailed,
        _ => state,
      };
}
