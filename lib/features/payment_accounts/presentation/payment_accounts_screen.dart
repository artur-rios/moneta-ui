import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/sellers.dart';
import '../data/api_payment_accounts_repository.dart';
import '../domain/payment_accounts.dart';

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
      children: [
        if (membership != null) Text(membership.name, style: text.labelLarge),
        Text(l10n.paymentAccountsTitle, style: text.headlineMedium),
        const SizedBox(height: 8),
        if (membership != null && !membership.active)
          Text(l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canManage)
          Text(l10n.paymentAccountsReadOnly),
        const SizedBox(height: 16),
        switch (accounts) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.paymentAccountsNone),
              for (final account in value) _AccountCard(account: account),
              if (value.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: const Key('open-payment-orders'),
                    onPressed: () =>
                        context.go('/sellers/$sellerId/payment-orders'),
                    child: Text(l10n.paymentOrdersTitle),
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

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account});

  final PaymentAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      key: Key('account-${account.company}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(companyName(account.company), style: text.titleMedium),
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
