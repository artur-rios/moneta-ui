import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/money.dart';
import '../../../shared/session/sellers.dart';
import '../data/api_coupons_repository.dart';
import '../domain/catalogue.dart';
import 'catalogue_screen.dart';

/// A seller's coupons, archived ones included.
final couponsProvider = FutureProvider.autoDispose.family<List<Coupon>, String>(
  (ref, sellerId) => ref.watch(couponsRepositoryProvider).coupons(sellerId),
);

final RegExp _codePattern = RegExp(r'^[A-Za-z0-9_-]{1,50}$');
final RegExp _percentPattern = RegExp(r'^[0-9]{1,3}(?:[.,][0-9]{1,2})?$');

/// A percentage as the [locale] writes it: `12.5`, `12,5`, `10`.
String _percent(num percent, String locale) =>
    NumberFormat('#,##0.##', locale).format(percent);

/// One line for [coupon]: its discount, duration, expiry, products, uses and whether it is archived.
String couponLine(
  AppLocalizations l10n,
  String locale,
  Coupon coupon,
  Map<String, String> productNames,
) => [
  if (coupon.percentOff case final percent?)
    l10n.couponPercentOff(_percent(percent, locale))
  else if (coupon.amountOff case final amount?)
    l10n.couponAmountOff(formatMoney(amount, coupon.currency ?? 'BRL', locale)),
  switch (coupon.duration) {
    'Once' => l10n.couponOnce,
    'Repeating' => l10n.couponForPeriods(coupon.durationPeriods ?? 0),
    'Forever' => l10n.couponForever,
    final other => other,
  },
  if (coupon.expiresAt case final expires?)
    l10n.couponUntil(DateFormat.yMMMd(locale).format(expires.toLocal())),
  if (coupon.products.isEmpty)
    l10n.couponAllProducts
  else
    coupon.products.map((id) => productNames[id] ?? id).join(', '),
  if (coupon.maxUses case final max?)
    l10n.couponUsesOf(coupon.uses, max)
  else
    l10n.couponUses(coupon.uses),
  if (coupon.archived) l10n.archived,
].join(' · ');

/// UC-18: a seller's coupons. Every member reads them; an Owner or Admin of an active seller creates and archives
/// them. A coupon never changes.
class CouponsScreen extends ConsumerWidget {
  const CouponsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManageCatalogue(membership);
    final products = switch (ref.watch(productsProvider(sellerId))) {
      AsyncData(:final value) => value,
      _ => const <Product>[],
    };
    final names = {for (final product in products) product.id: product.name};
    final coupons = ref.watch(couponsProvider(sellerId));

    return ResponsivePage(
      title: l10n.couponsTitle,
      subtitle: membership?.name,
      width: PageWidth.list,
      children: [
        if (membership != null && !membership.active)
          Text(l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canManage)
          Text(l10n.catalogueReadOnly),
        if (canManage)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              key: const Key('new-coupon'),
              onPressed: () => unawaited(_create(context, ref, products)),
              child: Text(l10n.newCoupon),
            ),
          ),
        const SizedBox(height: 16),
        switch (coupons) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.couponsNone),
              for (final (index, coupon) in value.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  child: ListTile(
                    title: Text(coupon.code),
                    subtitle: Text(couponLine(l10n, locale, coupon, names)),
                    trailing: canManage && !coupon.archived
                        ? IconButton(
                            key: Key('archive-coupon-${coupon.id}'),
                            tooltip: l10n.archive,
                            icon: const Icon(Icons.archive_outlined),
                            onPressed: () =>
                                unawaited(_archive(context, ref, coupon)),
                          )
                        : null,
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

  /// UC-18 steps 2 and 3.
  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    List<Product> products,
  ) async {
    final repository = ref.read(couponsRepositoryProvider);
    final unavailable = AppLocalizations.of(context).requestUnavailable;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _CouponDialog(
        products: [
          for (final product in products)
            if (!product.archived) product,
        ],
        save: (draft) async =>
            switch (await repository.create(sellerId, draft)) {
              CouponSaved() => null,
              CouponRefused(:final message) => message,
              CouponUnavailable() => unavailable,
            },
      ),
    );
    if (saved ?? false) {
      ref.invalidate(couponsProvider(sellerId));
    }
  }

  /// UC-18 step 4.
  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    Coupon coupon,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveCouponTitle(coupon.code)),
        content: Text(l10n.archiveCouponBody),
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
        .read(couponsRepositoryProvider)
        .archive(sellerId, coupon.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          CouponSaved() => l10n.couponArchived,
          CouponRefused(:final message) => message,
          CouponUnavailable() => l10n.requestUnavailable,
        }),
      ),
    );
    ref.invalidate(couponsProvider(sellerId));
  }
}

/// The coupon form (FR-CP-01). [save] answers null once saved, or why not.
class _CouponDialog extends StatefulWidget {
  const _CouponDialog({required this.products, required this.save});

  final List<Product> products;
  final Future<String?> Function(CouponDraft draft) save;

  @override
  State<_CouponDialog> createState() => _CouponDialogState();
}

class _CouponDialogState extends State<_CouponDialog> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _percent = TextEditingController();
  final _amount = TextEditingController();
  final _periods = TextEditingController();
  final _maxUses = TextEditingController();
  bool _byPercent = true;
  String _currency = 'BRL';
  String _duration = 'Once';
  DateTime? _expiresOn;
  final Set<String> _products = {};
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    _code.dispose();
    _percent.dispose();
    _amount.dispose();
    _periods.dispose();
    _maxUses.dispose();
    super.dispose();
  }

  CouponDraft _draft() => CouponDraft(
    code: _code.text.trim(),
    percentOff: _byPercent
        ? num.parse(_percent.text.trim().replaceAll(',', '.'))
        : null,
    amountOff: _byPercent ? null : parseMoney(_amount.text, _currency),
    currency: _byPercent ? null : _currency,
    duration: _duration,
    durationPeriods: _duration == 'Repeating'
        ? int.parse(_periods.text.trim())
        : null,
    // Good through the whole day picked, where the seller is.
    expiresAt: _expiresOn == null
        ? null
        : DateTime(
            _expiresOn!.year,
            _expiresOn!.month,
            _expiresOn!.day,
            23,
            59,
            59,
          ).toUtc(),
    maxUses: _maxUses.text.trim().isEmpty
        ? null
        : int.parse(_maxUses.text.trim()),
    products: [
      for (final product in widget.products)
        if (_products.contains(product.id)) product.id,
    ],
  );

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _problem = null;
    });
    final problem = await widget.save(_draft());
    if (!mounted) {
      return;
    }
    if (problem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _problem = problem;
    });
  }

  Future<void> _pickExpiry() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresOn ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 3650)),
    );
    if (picked != null && mounted) {
      setState(() => _expiresOn = picked);
    }
  }

  String? _atLeastOne(String? value, String message, {bool required = false}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return required ? message : null;
    }
    final number = int.tryParse(text);
    return number == null || number < 1 ? message : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return AlertDialog(
      title: Text(l10n.newCoupon),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('coupon-code'),
                controller: _code,
                decoration: InputDecoration(labelText: l10n.couponCode),
                validator: (value) {
                  final code = (value ?? '').trim();
                  if (code.isEmpty) {
                    return l10n.fieldRequired;
                  }
                  return _codePattern.hasMatch(code)
                      ? null
                      : l10n.couponCodeInvalid;
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    key: const Key('coupon-kind-percent'),
                    label: Text(l10n.couponKindPercent),
                    selected: _byPercent,
                    onSelected: (_) => setState(() => _byPercent = true),
                  ),
                  ChoiceChip(
                    key: const Key('coupon-kind-amount'),
                    label: Text(l10n.couponKindAmount),
                    selected: !_byPercent,
                    onSelected: (_) => setState(() => _byPercent = false),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_byPercent)
                TextFormField(
                  key: const Key('coupon-percent'),
                  controller: _percent,
                  decoration: InputDecoration(labelText: l10n.couponPercent),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final text = (value ?? '').trim();
                    final percent = _percentPattern.hasMatch(text)
                        ? num.parse(text.replaceAll(',', '.'))
                        : null;
                    return percent == null || percent <= 0 || percent > 100
                        ? l10n.couponPercentInvalid
                        : null;
                  },
                )
              else ...[
                TextFormField(
                  key: const Key('coupon-amount'),
                  controller: _amount,
                  decoration: InputDecoration(labelText: l10n.couponAmount),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final amount = parseMoney(value ?? '', _currency);
                    return amount == null || amount <= 0
                        ? l10n.priceAmountInvalid
                        : null;
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final currency in const ['BRL', 'USD'])
                      ChoiceChip(
                        key: Key('coupon-currency-$currency'),
                        label: Text(currency),
                        selected: _currency == currency,
                        onSelected: (_) => setState(() => _currency = currency),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final (duration, label) in [
                    ('Once', l10n.couponDurationOnce),
                    ('Repeating', l10n.couponDurationRepeating),
                    ('Forever', l10n.couponDurationForever),
                  ])
                    ChoiceChip(
                      key: Key('coupon-duration-$duration'),
                      label: Text(label),
                      selected: _duration == duration,
                      onSelected: (_) => setState(() => _duration = duration),
                    ),
                ],
              ),
              if (_duration == 'Repeating') ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('coupon-periods'),
                  controller: _periods,
                  decoration: InputDecoration(labelText: l10n.couponPeriods),
                  keyboardType: TextInputType.number,
                  validator: (value) => _atLeastOne(
                    value,
                    l10n.couponPeriodsInvalid,
                    required: true,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('coupon-max-uses'),
                controller: _maxUses,
                decoration: InputDecoration(labelText: l10n.couponMaxUses),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    _atLeastOne(value, l10n.couponMaxUsesInvalid),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: const Key('coupon-expiry'),
                  icon: const Icon(Icons.event),
                  label: Text(
                    _expiresOn == null
                        ? l10n.couponSetExpiry
                        : l10n.couponUntil(
                            DateFormat.yMMMd(locale).format(_expiresOn!),
                          ),
                  ),
                  onPressed: () => unawaited(_pickExpiry()),
                ),
              ),
              if (widget.products.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(l10n.couponProducts),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final product in widget.products)
                      FilterChip(
                        key: Key('coupon-product-${product.id}'),
                        label: Text(product.name),
                        selected: _products.contains(product.id),
                        onSelected: (selected) => setState(
                          () => selected
                              ? _products.add(product.id)
                              : _products.remove(product.id),
                        ),
                      ),
                  ],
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
        FilledButton(
          key: const Key('coupon-save'),
          onPressed: _saving ? null : () => unawaited(_save()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
