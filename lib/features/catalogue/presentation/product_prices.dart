import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/money.dart';
import '../../../shared/widgets/flush.dart';
import '../data/api_catalogue_repository.dart';
import '../domain/catalogue.dart';

/// A price interval as the page's language names it.
String priceIntervalName(AppLocalizations l10n, String interval) =>
    switch (interval) {
      'Monthly' => l10n.priceIntervalMonthly,
      'Yearly' => l10n.priceIntervalYearly,
      _ => interval,
    };

/// One line for [price]: its amounts, then its plan terms, then whether it is archived.
String priceLine(AppLocalizations l10n, String locale, Price price) {
  final terms = price.terms;
  return [
    [
      if (terms.amountBrl case final brl?) formatMoney(brl, 'BRL', locale),
      if (terms.amountUsd case final usd?) formatMoney(usd, 'USD', locale),
    ].join(' / '),
    if (terms.interval case final interval?) priceIntervalName(l10n, interval),
    if (terms.trialDays case final days?) l10n.priceTrial(days),
    if (terms.perSeat) l10n.pricePerSeatShort,
    if (price.archived) l10n.archived,
  ].join(' · ');
}

/// UC-17: a product's prices, and for an Owner or Admin of an active seller, adding, changing and archiving them.
class ProductPrices extends ConsumerWidget {
  const ProductPrices({
    required this.sellerId,
    required this.product,
    required this.canManage,
    required this.onChanged,
    super.key,
  });

  final String sellerId;
  final Product product;
  final bool canManage;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final price in product.prices)
          ListTile(
            dense: true,
            leading: const Icon(Icons.sell_outlined),
            title: Text(priceLine(l10n, locale, price)),
            trailing: canManage && !price.archived
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: Key('edit-price-${price.id}'),
                        tooltip: l10n.editPrice,
                        icon: const Icon(Icons.edit),
                        onPressed: () => unawaited(_edit(context, ref, price)),
                      ),
                      IconButton(
                        key: Key('archive-price-${price.id}'),
                        tooltip: l10n.archive,
                        icon: const Icon(Icons.archive_outlined),
                        onPressed: () =>
                            unawaited(_archive(context, ref, price)),
                      ),
                    ],
                  )
                : null,
          ),
        if (canManage && !product.archived)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Flush(
              start: true,
              child: TextButton.icon(
                key: Key('add-price-${product.id}'),
                icon: const Icon(Icons.add),
                label: Text(l10n.addPrice),
                onPressed: () => unawaited(_edit(context, ref, null)),
              ),
            ),
          ),
      ],
    );
  }

  /// UC-17 steps 1 to 3: a new price, or [price]'s terms; a used price can be replaced by a new one (AF-05).
  Future<void> _edit(BuildContext context, WidgetRef ref, Price? price) async {
    final repository = ref.read(catalogueRepositoryProvider);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _PriceDialog(
        plan: product.plan,
        price: price,
        save: (terms) => price == null
            ? repository.createPrice(sellerId, product.id, terms)
            : repository.updatePrice(sellerId, price.id, terms),
        replace: price == null
            ? null
            : (terms) async {
                final created = await repository.createPrice(
                  sellerId,
                  product.id,
                  terms,
                );
                return created is PriceSaved
                    ? repository.archivePrice(sellerId, price.id)
                    : created;
              },
      ),
    );
    if (saved ?? false) {
      onChanged();
    }
  }

  /// UC-17 step 4.
  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    Price price,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archivePriceTitle),
        content: Text(l10n.archiveProductBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('archive-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.archive),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) {
      return;
    }
    final result = await ref
        .read(catalogueRepositoryProvider)
        .archivePrice(sellerId, price.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          PriceSaved() => l10n.priceArchived,
          PriceRefused(:final message) => message,
          PriceUnavailable() => l10n.requestUnavailable,
        }),
      ),
    );
    onChanged();
  }
}

/// The price form: amounts in BRL, USD or both and, for a plan, the interval, a trial and seats (FR-CT-05). [save]
/// answers the API's result; when a checkout has used the price, [replace] creates a new one and archives it.
class _PriceDialog extends StatefulWidget {
  const _PriceDialog({
    required this.plan,
    required this.price,
    required this.save,
    required this.replace,
  });

  final bool plan;
  final Price? price;
  final Future<PriceResult> Function(PriceTerms terms) save;
  final Future<PriceResult> Function(PriceTerms terms)? replace;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  final _form = GlobalKey<FormState>();
  late final PriceTerms? _old = widget.price?.terms;
  late final _brl = TextEditingController(
    text: _old?.amountBrl == null ? '' : editableMoney(_old!.amountBrl!, 'BRL'),
  );
  late final _usd = TextEditingController(
    text: _old?.amountUsd == null ? '' : editableMoney(_old!.amountUsd!, 'USD'),
  );
  late final _trial = TextEditingController(
    text: _old?.trialDays?.toString() ?? '',
  );
  late String _interval = _old?.interval ?? 'Monthly';
  late bool _perSeat = _old?.perSeat ?? false;
  String? _problem;
  bool _used = false;
  bool _saving = false;

  @override
  void dispose() {
    _brl.dispose();
    _usd.dispose();
    _trial.dispose();
    super.dispose();
  }

  PriceTerms _terms() => PriceTerms(
    amountBrl: parseMoney(_brl.text, 'BRL'),
    amountUsd: parseMoney(_usd.text, 'USD'),
    interval: widget.plan ? _interval : null,
    trialDays: widget.plan && _trial.text.trim().isNotEmpty
        ? int.parse(_trial.text.trim())
        : null,
    perSeat: widget.plan && _perSeat,
  );

  Future<void> _submit(
    Future<PriceResult> Function(PriceTerms terms) call,
  ) async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _problem = null;
    });
    final result = await call(_terms());
    if (!mounted) {
      return;
    }
    if (result is PriceSaved) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _used = result is PriceRefused && result.used;
      _problem = switch (result) {
        PriceRefused(used: true) => l10n.priceUsed,
        PriceRefused(:final message) => message,
        _ => l10n.requestUnavailable,
      };
    });
  }

  String? _amount(String? text, AppLocalizations l10n, String currency) {
    final value = (text ?? '').trim();
    if (value.isEmpty) {
      return _brl.text.trim().isEmpty && _usd.text.trim().isEmpty
          ? l10n.priceAmountRequired
          : null;
    }
    final parsed = parseMoney(value, currency);
    return parsed == null || parsed <= 0 ? l10n.priceAmountInvalid : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.price == null ? l10n.newPrice : l10n.editPrice),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('price-brl'),
                controller: _brl,
                decoration: InputDecoration(labelText: l10n.priceAmountBrl),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) => _amount(value, l10n, 'BRL'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('price-usd'),
                controller: _usd,
                decoration: InputDecoration(labelText: l10n.priceAmountUsd),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? null
                    : _amount(value, l10n, 'USD'),
              ),
              if (widget.plan) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final interval in const ['Monthly', 'Yearly'])
                      ChoiceChip(
                        key: Key('price-interval-$interval'),
                        label: Text(priceIntervalName(l10n, interval)),
                        selected: _interval == interval,
                        onSelected: (_) => setState(() => _interval = interval),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('price-trial'),
                  controller: _trial,
                  decoration: InputDecoration(labelText: l10n.priceTrialDays),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) {
                      return null;
                    }
                    final days = int.tryParse(text);
                    return days == null || days < 1 || days > 365
                        ? l10n.priceTrialInvalid
                        : null;
                  },
                ),
                SwitchListTile(
                  key: const Key('price-per-seat'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pricePerSeat),
                  value: _perSeat,
                  onChanged: (value) => setState(() => _perSeat = value),
                ),
              ],
              if (_problem case final problem?) ...[
                const SizedBox(height: 12),
                Text(
                  problem,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        if (_used && widget.replace != null)
          FilledButton(
            key: const Key('price-replace'),
            onPressed: _saving
                ? null
                : () => unawaited(_submit(widget.replace!)),
            child: Text(l10n.priceReplace),
          )
        else
          FilledButton(
            key: const Key('price-save'),
            onPressed: _saving ? null : () => unawaited(_submit(widget.save)),
            child: Text(l10n.save),
          ),
      ],
    );
  }
}
