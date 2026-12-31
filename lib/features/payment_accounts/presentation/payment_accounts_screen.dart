import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/layout/page_layout.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/notice.dart';
import '../data/api_payment_accounts_repository.dart';
import '../domain/payment_accounts.dart';
import 'payment_orders_screen.dart';

/// The companies Moneta can connect accounts at.
final paymentCompaniesProvider =
    FutureProvider.autoDispose<List<PaymentCompany>>(
      (ref) => ref.watch(paymentAccountsRepositoryProvider).companies(),
    );

/// A seller's active payment accounts.
final paymentAccountsProvider = FutureProvider.autoDispose
    .family<List<PaymentAccount>, String>(
      (ref, sellerId) =>
          ref.watch(paymentAccountsRepositoryProvider).list(sellerId),
    );

/// A company's name as people know it; the identifier, capitalised, for one Moneta does not name yet.
String companyName(String company) => switch (company) {
  'stripe' => 'Stripe',
  'pagarme' => 'Pagar.me',
  'pagbank' => 'PagBank',
  'paypal' => 'PayPal',
  '' => '',
  _ => company[0].toUpperCase() + company.substring(1),
};

/// The membership's seller if it may change its payment accounts: an Owner of an active seller (BR-05, FR-PL-14).
bool canManagePaymentAccounts(SellerMembership? membership) =>
    membership != null &&
    membership.role == SellerRole.owner &&
    membership.active;

/// A seller's payment accounts (UC-08): every member reads them, without secrets; an Owner of an active seller
/// connects one at each company not connected yet.
class PaymentAccountsScreen extends ConsumerWidget {
  const PaymentAccountsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManagePaymentAccounts(membership);
    final accounts = ref.watch(paymentAccountsProvider(sellerId));
    final companies = ref.watch(paymentCompaniesProvider);

    return ResponsivePage(
      title: l10n.paymentAccountsTitle,
      subtitle: membership?.name,
      width: PageWidth.list,
      children: [
        if (membership != null && !membership.active)
          Notice(message: l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canManage)
          Text(l10n.paymentAccountsReadOnly),
        const SizedBox(height: 16),
        switch (accounts) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.paymentAccountsNone),
              for (final (index, account) in value.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                _AccountCard(
                  sellerId: sellerId,
                  account: account,
                  canManage: canManage,
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  children: [
                    if (value.isNotEmpty)
                      TextButton(
                        key: const Key('open-payment-orders'),
                        onPressed: () =>
                            context.go('/sellers/$sellerId/payment-orders'),
                        child: Text(l10n.paymentOrdersTitle),
                      ),
                    // UC-11: manual Pix needs no payment account, so a seller without one reaches it too.
                    TextButton(
                      key: const Key('open-manual-pix'),
                      onPressed: () =>
                          context.go('/sellers/$sellerId/manual-pix'),
                      child: Text(l10n.manualPixTitle),
                    ),
                  ],
                ),
              ),
              if (canManage)
                ..._connectable(context, l10n, text, value, companies),
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  List<Widget> _connectable(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme text,
    List<PaymentAccount> accounts,
    AsyncValue<List<PaymentCompany>> companies,
  ) {
    final open = switch (companies) {
      AsyncData(:final value) => [
        for (final company in value)
          if (accounts.every((account) => account.company != company.company))
            company,
      ],
      _ => const <PaymentCompany>[],
    };
    if (open.isEmpty) {
      return const [];
    }
    return [
      const SizedBox(height: 24),
      Text(l10n.paymentAccountsConnectOne, style: text.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final company in open)
            OutlinedButton(
              key: Key('connect-${company.company}'),
              onPressed: () => context.go(
                '/sellers/$sellerId/payment-accounts/connect/${company.company}',
              ),
              child: Text(companyName(company.company)),
            ),
        ],
      ),
    ];
  }
}

/// A payment method as the page's language names it.
String methodName(AppLocalizations l10n, String method) => switch (method) {
  'Card' => l10n.methodCard,
  'Pix' => l10n.methodPix,
  _ => method,
};

/// "Card · BRL, USD".
String servedLine(AppLocalizations l10n, PaymentAccount account) => [
  account.methods.map((method) => methodName(l10n, method)).join(', '),
  account.currencies.join(', '),
].join(' · ');

class _AccountCard extends ConsumerWidget {
  const _AccountCard({
    required this.sellerId,
    required this.account,
    required this.canManage,
  });

  final String sellerId;
  final PaymentAccount account;
  final bool canManage;

  /// UC-10 steps 3 to 7, AF-05: the Owner is told which orders it alone serves before confirming.
  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final orders = await ref.read(paymentOrdersProvider(sellerId).future);
    if (!context.mounted) {
      return;
    }
    final alone = [
      for (final order in orders)
        if (order.accounts.length == 1 &&
            order.accounts.single.id == account.id)
          order,
    ];
    final confirmed = await showBifrostDialog<bool>(
      context: context,
      size: BifrostDialogSize.confirmation,
      title: l10n.removeAccountTitle(companyName(account.company)),
      content: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.removeAccountBody),
          for (final order in alone) ...[
            const SizedBox(height: 8),
            Text(
              l10n.removeAccountOnlyOne(
                methodName(l10n, order.method),
                order.currency,
              ),
            ),
          ],
        ],
      ),
      actions: (context) => [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('remove-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.remove),
        ),
      ],
    );
    if (!(confirmed ?? false)) {
      return;
    }
    final result = await ref
        .read(paymentAccountsRepositoryProvider)
        .remove(sellerId, account.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Connected() => l10n.paymentAccountRemoved,
          ConnectRefused(:final message) => message,
          ConnectUnavailable() => l10n.requestUnavailable,
        }),
      ),
    );
    ref
      ..invalidate(paymentAccountsProvider(sellerId))
      ..invalidate(paymentOrdersProvider(sellerId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = Text(companyName(account.company), style: text.titleMedium);
    final actions = Wrap(
      alignment: WrapAlignment.end,
      children: [
        TextButton(
          key: Key('replace-${account.company}'),
          onPressed: () => context.go(
            '/sellers/$sellerId/payment-accounts/${account.id}/credentials',
          ),
          child: Text(l10n.replaceCredentials),
        ),
        TextButton(
          key: Key('remove-${account.company}'),
          onPressed: () => unawaited(_remove(context, ref)),
          child: Text(l10n.remove),
        ),
      ],
    );
    return Card(
      key: Key('account-${account.company}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!canManage)
              name
            // In a phone's width the actions go under the name, where beside it they would crush it.
            else if (windowClassOf(context) == BifrostWindowClass.compact) ...[
              name,
              Align(alignment: AlignmentDirectional.centerEnd, child: actions),
            ] else
              Row(
                children: [
                  Expanded(child: name),
                  actions,
                ],
              ),
            Text(servedLine(l10n, account)),
            const SizedBox(height: 8),
            for (final hint in account.credentials)
              Row(
                children: [
                  Expanded(child: Text(hint.label, style: text.labelMedium)),
                  Expanded(
                    flex: 2,
                    child: Text(
                      hint.secret ? '•••• ${hint.shown}' : hint.shown,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Text(
              l10n.paymentAccountsNotificationAddress,
              style: text.labelMedium,
            ),
            Row(
              children: [
                Expanded(child: SelectableText(account.notificationAddress)),
                IconButton(
                  key: Key('copy-address-${account.company}'),
                  tooltip: l10n.copy,
                  icon: const Icon(Icons.copy),
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(context);
                    unawaited(
                      Clipboard.setData(
                        ClipboardData(text: account.notificationAddress),
                      ).then(
                        (_) => messenger.showSnackBar(
                          SnackBar(
                            content: Text(l10n.paymentAccountsAddressCopied),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
