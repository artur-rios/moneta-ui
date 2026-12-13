import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/sellers.dart';
import '../data/api_payment_accounts_repository.dart';
import '../domain/payment_accounts.dart';
import 'payment_accounts_screen.dart';

/// A seller's payment orders.
final paymentOrdersProvider = FutureProvider.autoDispose
    .family<List<PaymentOrder>, String>(
      (ref, sellerId) =>
          ref.watch(paymentAccountsRepositoryProvider).orders(sellerId),
    );

/// The API's refusal the page words itself; the others name an account, and are shown as the API wrote them.
String ordersRefusal(AppLocalizations l10n, String message) =>
    switch (message) {
      'The payment accounts changed meanwhile. Read the orders again.' =>
        l10n.paymentOrdersStale,
      _ => message,
    };

/// UC-09: for each method and currency, the order in which checkouts use the accounts and fall back along them. Every
/// member reads it; an Owner of an active seller moves accounts up and down and saves.
class PaymentOrdersScreen extends ConsumerStatefulWidget {
  const PaymentOrdersScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<PaymentOrdersScreen> createState() =>
      _PaymentOrdersScreenState();
}

class _PaymentOrdersScreenState extends ConsumerState<PaymentOrdersScreen> {
  /// The Owner's changes, until saved or read again.
  List<PaymentOrder>? _draft;
  String? _problem;
  bool _saving = false;

  void _move(List<PaymentOrder> orders, int order, int from, int to) {
    final accounts = [...orders[order].accounts];
    final moved = accounts.removeAt(from);
    accounts.insert(to, moved);
    setState(() {
      _draft = [
        for (var i = 0; i < orders.length; i++)
          i == order ? orders[i].withAccounts(accounts) : orders[i],
      ];
    });
  }

  Future<void> _save(List<PaymentOrder> orders) async {
    setState(() {
      _saving = true;
      _problem = null;
    });
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(paymentAccountsRepositoryProvider).saveOrders(
      widget.sellerId,
      [
        for (final order in orders)
          if (order.accounts.isNotEmpty) order,
      ],
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _draft = null;
      _problem = switch (result) {
        OrdersSaved() => null,
        OrdersRefused(:final message) => ordersRefusal(l10n, message),
        OrdersUnavailable() => l10n.requestUnavailable,
      };
    });
    if (result is OrdersSaved) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.paymentOrdersSaved)));
    }
    // AF-03: whatever the API answered, the page shows the orders as they are now.
    ref.invalidate(paymentOrdersProvider(widget.sellerId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == widget.sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManagePaymentAccounts(membership);
    final loaded = ref.watch(paymentOrdersProvider(widget.sellerId));

    return ResponsivePage(
      children: [
        if (membership != null) Text(membership.name, style: text.labelLarge),
        Text(l10n.paymentOrdersTitle, style: text.headlineMedium),
        const SizedBox(height: 8),
        Text(l10n.paymentOrdersIntro),
        if (membership != null && !membership.active)
          Text(l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canManage)
          Text(l10n.paymentAccountsReadOnly),
        const SizedBox(height: 16),
        if (_problem case final problem?) ...[
          Text(
            problem,
            style: text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 12),
        ],
        switch (loaded) {
          AsyncData(:final value) => _orders(
            context,
            l10n,
            text,
            _draft ?? value,
            canManage,
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  Widget _orders(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme text,
    List<PaymentOrder> orders,
    bool canManage,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var o = 0; o < orders.length; o++)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${methodName(l10n, orders[o].method)} · ${orders[o].currency}',
                  style: text.titleMedium,
                ),
                if (orders[o].accounts.isEmpty)
                  Text(l10n.paymentOrderEmpty)
                else if (orders[o].accounts.length == 1)
                  // AF-04: nothing to order.
                  Text(l10n.paymentOrderSingle),
                for (var a = 0; a < orders[o].accounts.length; a++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text('${a + 1}'),
                    title: Text(companyName(orders[o].accounts[a].company)),
                    trailing: canManage && orders[o].accounts.length > 1
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                key: Key(
                                  'order-${orders[o].method}-${orders[o].currency}-up-${orders[o].accounts[a].id}',
                                ),
                                tooltip: l10n.moveUp,
                                icon: const Icon(Icons.arrow_upward),
                                onPressed: a == 0
                                    ? null
                                    : () => _move(orders, o, a, a - 1),
                              ),
                              IconButton(
                                key: Key(
                                  'order-${orders[o].method}-${orders[o].currency}-down-${orders[o].accounts[a].id}',
                                ),
                                tooltip: l10n.moveDown,
                                icon: const Icon(Icons.arrow_downward),
                                onPressed: a == orders[o].accounts.length - 1
                                    ? null
                                    : () => _move(orders, o, a, a + 1),
                              ),
                            ],
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ),
      if (canManage && orders.any((order) => order.accounts.length > 1)) ...[
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            key: const Key('orders-save'),
            onPressed: _saving ? null : () => unawaited(_save(orders)),
            child: Text(l10n.save),
          ),
        ),
      ],
    ],
  );
}
