import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/money.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/customer_records.dart';
import '../domain/plan_change.dart';

/// The prices a subscription may move to (UC-28 step 1).
final customerChangePricesProvider = FutureProvider.autoDispose
    .family<List<PriceOption>, String>(
      (ref, subscriptionId) => ref
          .watch(customerAreaRepositoryProvider)
          .changePrices(subscriptionId),
    );

/// UC-28: the customer picks another price or number of seats for [subscription]; the dialog closes with the outcome
/// once the API took the change, and stays open, saying why, when it refused it.
class ChangePlanDialog extends ConsumerStatefulWidget {
  const ChangePlanDialog({required this.subscription, super.key});

  final CustomerSubscription subscription;

  @override
  ConsumerState<ChangePlanDialog> createState() => _ChangePlanDialogState();
}

class _ChangePlanDialogState extends ConsumerState<ChangePlanDialog> {
  late final TextEditingController _seats = TextEditingController(
    text: '${widget.subscription.quantity}',
  );
  String? _priceId;
  ChangeProblem? _problem;
  bool _failed = false;
  bool _busy = false;

  @override
  void dispose() {
    _seats.dispose();
    super.dispose();
  }

  Future<void> _change(PriceOption price) async {
    final quantity = price.perSeat ? int.tryParse(_seats.text.trim()) : 1;
    if (quantity == null || quantity < 1) {
      setState(() => _problem = ChangeProblem.quantity);
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
      _failed = false;
    });
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .changePlan(
          widget.subscription.id,
          priceId: price.id,
          quantity: quantity,
        );
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case ChangeRefused(:final problem):
        setState(() {
          _busy = false;
          _problem = problem;
        });
      case ChangeUnavailable():
        setState(() {
          _busy = false;
          _failed = true;
        });
      default:
        Navigator.of(context).pop(outcome);
    }
  }

  String _terms(AppLocalizations l10n, String locale, PriceOption price) {
    final amount = formatMoney(price.amount, price.currency, locale);
    final terms =
        '${price.productName}, ${price.interval == 'Yearly' ? l10n.checkoutYearly(amount) : l10n.checkoutMonthly(amount)}';
    return price.current ? l10n.customerChangeCurrent(terms) : terms;
  }

  static String _problemText(AppLocalizations l10n, ChangeProblem problem) =>
      switch (problem) {
        ChangeProblem.declined => l10n.customerChangeDeclined,
        ChangeProblem.noCard => l10n.customerChangeNoCard,
        ChangeProblem.quantity => l10n.customerChangeQuantity,
        ChangeProblem.priceUnavailable => l10n.customerChangePriceUnavailable,
        ChangeProblem.closed => l10n.customerChangeClosed,
        ChangeProblem.waiting => l10n.customerChangeStillWaiting,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final prices = ref.watch(
      customerChangePricesProvider(widget.subscription.id),
    );
    final options = switch (prices) {
      AsyncData(:final value) => value,
      _ => const <PriceOption>[],
    };
    final selected =
        options.where((price) => price.id == _priceId).firstOrNull ??
        options.where((price) => price.current).firstOrNull ??
        options.firstOrNull;
    final message = _problem == null
        ? (_failed ? l10n.requestUnavailable : null)
        : _problemText(l10n, _problem!);

    return AlertDialog(
      title: Text(l10n.customerChangePlan),
      content: SizedBox(
        width: 420,
        child: switch (prices) {
          AsyncError() => Text(l10n.requestUnavailable),
          AsyncData() => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                key: const Key('customer-change-price'),
                initialValue: selected?.id,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.customerChangePrice,
                ),
                items: [
                  for (final price in options)
                    DropdownMenuItem(
                      value: price.id,
                      child: Text(_terms(l10n, locale, price)),
                    ),
                ],
                onChanged: _busy ? null : (id) => setState(() => _priceId = id),
              ),
              if (selected?.perSeat ?? false) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('customer-change-seats'),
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
              Text(l10n.customerChangeNote),
              if (message != null) ...[
                const SizedBox(height: 12),
                Text(
                  message,
                  key: const Key('customer-change-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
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
          key: const Key('customer-change-confirm'),
          onPressed: _busy || selected == null ? null : () => _change(selected),
          child: Text(l10n.customerChangeConfirm),
        ),
      ],
    );
  }
}
