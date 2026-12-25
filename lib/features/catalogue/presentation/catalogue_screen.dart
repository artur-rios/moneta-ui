import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/flush.dart';
import '../data/api_catalogue_repository.dart';
import '../domain/catalogue.dart';
import 'product_prices.dart';

/// A seller's products, archived ones included.
final productsProvider = FutureProvider.autoDispose
    .family<List<Product>, String>(
      (ref, sellerId) =>
          ref.watch(catalogueRepositoryProvider).products(sellerId),
    );

/// The membership's seller if it may change its catalogue: an Owner or Admin of an active seller (BR-05).
bool canManageCatalogue(SellerMembership? membership) =>
    membership != null &&
    membership.active &&
    (membership.role == SellerRole.owner ||
        membership.role == SellerRole.admin);

/// A product kind as the page's language names it.
String productKindName(AppLocalizations l10n, String kind) => switch (kind) {
  'Plan' => l10n.productKindPlan,
  'OneOff' => l10n.productKindOneOff,
  _ => kind,
};

/// UC-16: a seller's products. Every member reads them; an Owner or Admin of an active seller creates, renames and
/// archives them.
class CatalogueScreen extends ConsumerWidget {
  const CatalogueScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManageCatalogue(membership);
    final products = ref.watch(productsProvider(sellerId));

    return ResponsivePage(
      title: l10n.catalogueTitle,
      subtitle: membership?.name,
      width: PageWidth.list,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Flush(
            start: true,
            child: TextButton.icon(
              key: const Key('open-coupons'),
              icon: const Icon(Icons.local_offer_outlined),
              label: Text(l10n.couponsTitle),
              onPressed: () => context.go('/sellers/$sellerId/coupons'),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (membership != null && !membership.active)
          Text(l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canManage)
          Text(l10n.catalogueReadOnly),
        if (canManage)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              key: const Key('new-product'),
              onPressed: () => unawaited(_edit(context, ref, null)),
              child: Text(l10n.newProduct),
            ),
          ),
        const SizedBox(height: 16),
        switch (products) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.productsNone),
              for (final (index, product) in value.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        title: Text(product.name),
                        subtitle: Text(
                          [
                            productKindName(l10n, product.kind),
                            if (product.archived) l10n.archived,
                            ?product.description,
                          ].join(' · '),
                        ),
                        trailing: canManage
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    key: Key('edit-${product.id}'),
                                    tooltip: l10n.edit,
                                    icon: const Icon(Icons.edit),
                                    onPressed: () =>
                                        unawaited(_edit(context, ref, product)),
                                  ),
                                  if (!product.archived)
                                    IconButton(
                                      key: Key('archive-${product.id}'),
                                      tooltip: l10n.archive,
                                      icon: const Icon(Icons.archive_outlined),
                                      onPressed: () => unawaited(
                                        _archive(context, ref, product),
                                      ),
                                    ),
                                ],
                              )
                            : null,
                      ),
                      ProductPrices(
                        sellerId: sellerId,
                        product: product,
                        canManage: canManage,
                        onChanged: () =>
                            ref.invalidate(productsProvider(sellerId)),
                      ),
                    ],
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

  /// UC-16 steps 2 and 3: a new product, or [product]'s name and description.
  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Product? product,
  ) async {
    final repository = ref.read(catalogueRepositoryProvider);
    final unavailable = AppLocalizations.of(context).requestUnavailable;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _ProductDialog(
        product: product,
        save: (name, description, kind) async {
          final result = product == null
              ? await repository.create(
                  sellerId,
                  name: name,
                  description: description,
                  kind: kind,
                )
              : await repository.update(
                  sellerId,
                  product.id,
                  name: name,
                  description: description,
                );
          return switch (result) {
            ProductSaved() => null,
            ProductRefused(:final message) => message,
            ProductUnavailable() => unavailable,
          };
        },
      ),
    );
    if (saved ?? false) {
      ref.invalidate(productsProvider(sellerId));
    }
  }

  /// UC-16 step 4.
  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveProductTitle(product.name)),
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
        .archive(sellerId, product.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          ProductSaved() => l10n.productArchived,
          ProductRefused(:final message) => message,
          ProductUnavailable() => l10n.requestUnavailable,
        }),
      ),
    );
    ref.invalidate(productsProvider(sellerId));
  }
}

/// The product form: a name, a description and, for a new product only, its kind (FR-CT-02). [save] answers null
/// once saved, or why not.
class _ProductDialog extends StatefulWidget {
  const _ProductDialog({required this.product, required this.save});

  final Product? product;
  final Future<String?> Function(String name, String? description, String kind)
  save;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late String _kind = widget.product?.kind ?? 'Plan';
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _problem = null;
    });
    final description = _description.text.trim();
    final problem = await widget.save(
      _name.text.trim(),
      description.isEmpty ? null : description,
      _kind,
    );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.product == null ? l10n.newProduct : l10n.editProduct),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('product-name'),
              controller: _name,
              decoration: InputDecoration(labelText: l10n.productName),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('product-description'),
              controller: _description,
              decoration: InputDecoration(labelText: l10n.productDescription),
              maxLines: 3,
            ),
            if (widget.product == null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final kind in const ['Plan', 'OneOff'])
                    ChoiceChip(
                      key: Key('product-kind-$kind'),
                      label: Text(productKindName(l10n, kind)),
                      selected: _kind == kind,
                      onSelected: (_) => setState(() => _kind = kind),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(l10n.productKindFixed),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('product-save'),
          onPressed: _saving ? null : () => unawaited(_save()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
