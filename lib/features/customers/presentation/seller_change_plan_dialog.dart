import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/dates.dart';
import '../../../shared/plan_change.dart';
import '../../../shared/plan_change_messages.dart';
import '../data/api_customers_repository.dart';
import '../domain/customers.dart';

/// The prices a subscription of the seller, in a currency, may move to (UC-28 step 1).
final sellerChangePricesProvider = FutureProvider.autoDispose
    .family<
      List<PriceOption>,
      ({String sellerId, String currency, String currentPriceId})
    >(
      (ref, key) => ref
          .watch(customersRepositoryProvider)
          .changePrices(
            key.sellerId,
            currency: key.currency,
            currentPriceId: key.currentPriceId,
          ),
    );

/// UC-28 in the seller area: an Owner or Admin moves a customer's subscription to another price of the seller's plans,
/// changes its seats, or sets or removes its coupon, or several at once. The dialog closes with what the API took,
/// and stays open, saying why, when it refused.
///
/// The price and seats are sent only when they differ from the subscription's, or when the coupon is left as it is:
/// the current terms alone keep them, and drop a change scheduled for the renewal, as in the customer area.
class SellerChangePlanDialog extends ConsumerStatefulWidget {
  const SellerChangePlanDialog({
    required this.sellerId,
    required this.subscription,
    super.key,
  });

  final String sellerId;
  final CustomerPageSubscription subscription;

  @override
  ConsumerState<SellerChangePlanDialog> createState() =>
      _SellerChangePlanDialogState();
}

class _SellerChangePlanDialogState
    extends ConsumerState<SellerChangePlanDialog> {
  late final _seats = TextEditingController(
    text: '${widget.subscription.quantity}',
  );
  final _coupon = TextEditingController();
  String? _priceId;
  bool _removeCoupon = false;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _seats.dispose();
    _coupon.dispose();
    super.dispose();
  }

  /// The prices offered, with the subscription's own first when the catalogue no longer lists it (archived): its seats
  /// or coupon may still change.
  List<PriceOption> _options(List<PriceOption> prices) {
    final s = widget.subscription;
    if (prices.any((price) => price.current)) {
      return prices;
    }
    return [
      if ((s.unitAmount, s.interval) case (final amount?, final interval?))
        PriceOption(
          id: s.priceId,
          productName: s.productName,
          interval: interval,
          amount: amount,
          currency: s.currency,
          perSeat: s.perSeat,
          current: true,
        ),
      ...prices,
    ];
  }

  Future<void> _change(PriceOption price) async {
    final l10n = AppLocalizations.of(context);
    final s = widget.subscription;
    final quantity = price.perSeat ? int.tryParse(_seats.text.trim()) : 1;
    if (quantity == null || quantity < 1) {
      setState(
        () => _error = planChangeProblemText(
          l10n,
          ChangeProblem.quantity,
          PlanChangeAudience.seller,
        ),
      );
      return;
    }
    final code = _removeCoupon ? '' : _coupon.text.trim();
    final couponAsked = _removeCoupon || code.isNotEmpty;
    final planAsked =
        price.id != s.priceId || quantity != s.quantity || !couponAsked;
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await ref
        .read(customersRepositoryProvider)
        .changeSubscription(
          widget.sellerId,
          s.id,
          priceId: planAsked ? price.id : null,
          quantity: planAsked ? quantity : null,
          couponCode: code.isEmpty ? null : code,
          removeCoupon: _removeCoupon,
        );
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case ChangeTaken():
        Navigator.of(context).pop(outcome);
      case ChangeRefused(:final problem):
        setState(() {
          _busy = false;
          _error = planChangeProblemText(
            l10n,
            problem,
            PlanChangeAudience.seller,
          );
        });
      case ChangeDenied(:final message):
        setState(() {
          _busy = false;
          _error = message;
        });
      case ChangeUnavailable():
        setState(() {
          _busy = false;
          _error = l10n.requestUnavailable;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final s = widget.subscription;
    final prices = ref.watch(
      sellerChangePricesProvider((
        sellerId: widget.sellerId,
        currency: s.currency,
        currentPriceId: s.priceId,
      )),
    );
    final options = switch (prices) {
      AsyncData(:final value) => _options(value),
      _ => const <PriceOption>[],
    };
    final selected =
        options.where((price) => price.id == _priceId).firstOrNull ??
        options.where((price) => price.current).firstOrNull ??
        options.firstOrNull;

    return AlertDialog(
      title: Text(l10n.customerChangePlan),
      content: SizedBox(
        width: 440,
        child: switch (prices) {
          AsyncError() => Text(l10n.requestUnavailable),
          AsyncData() => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  key: const Key('seller-change-price'),
                  initialValue: selected?.id,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.customerChangePrice,
                  ),
                  items: [
                    for (final price in options)
                      DropdownMenuItem(
                        value: price.id,
                        child: Text(priceOptionText(l10n, locale, price)),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (id) => setState(() => _priceId = id),
                ),
                if (selected?.perSeat ?? false) ...[
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('seller-change-seats'),
                    controller: _seats,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: l10n.customerChangeSeats,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  key: const Key('seller-change-coupon'),
                  controller: _coupon,
                  enabled: !_busy && !_removeCoupon,
                  decoration: InputDecoration(labelText: l10n.checkoutCoupon),
                ),
                if (s.couponCode case final code?)
                  CheckboxListTile(
                    key: const Key('seller-change-remove-coupon'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _removeCoupon,
                    title: Text(l10n.sellerChangeRemoveCoupon(code)),
                    onChanged: _busy
                        ? null
                        : (value) =>
                              setState(() => _removeCoupon = value ?? false),
                  ),
                const SizedBox(height: 12),
                Text(l10n.sellerChangeNote),
                if (s.scheduledChange case final change?) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.sellerChangeDropsScheduled(
                      formatDate(change.at, locale),
                    ),
                    key: const Key('seller-change-drops-scheduled'),
                  ),
                ],
                if (_error case final error?) ...[
                  const SizedBox(height: 12),
                  Text(
                    error,
                    key: const Key('seller-change-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('seller-change-confirm'),
          onPressed: _busy || selected == null ? null : () => _change(selected),
          child: Text(l10n.customerChangeConfirm),
        ),
      ],
    );
  }
}
