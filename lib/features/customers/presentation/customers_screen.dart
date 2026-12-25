import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../data/api_customers_repository.dart';
import '../domain/customers.dart';

/// The seller's customers matching a search, or the newest without one (UC-40 steps 1 and 2).
final customersProvider = FutureProvider.autoDispose
    .family<List<SellerCustomer>, ({String sellerId, String search})>(
      (ref, query) => ref
          .watch(customersRepositoryProvider)
          .search(
            query.sellerId,
            search: query.search.isEmpty ? null : query.search,
          ),
    );

/// UC-40 steps 1 and 2: every member searches the seller's customers by email, name or reference, and opens one.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _field = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final customers = ref.watch(
      customersProvider((sellerId: widget.sellerId, search: _search)),
    );

    return ResponsivePage(
      title: l10n.customersTitle,
      width: PageWidth.list,
      children: [
        TextField(
          key: const Key('customers-search'),
          controller: _field,
          decoration: InputDecoration(
            labelText: l10n.customersSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (value) => setState(() => _search = value.trim()),
        ),
        const SizedBox(height: 16),
        switch (customers) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.customersNone),
              for (final (index, customer) in value.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  child: ListTile(
                    key: Key('customer-${customer.id}'),
                    title: Text(
                      customer.name ?? customer.email ?? l10n.customerErased,
                    ),
                    subtitle: Text(
                      [
                        ?customer.email,
                        if (customer.reference case final reference?)
                          l10n.customerReference(reference),
                        l10n.customerSince(
                          formatDate(customer.createdAt, locale),
                        ),
                      ].join(' · '),
                    ),
                    onTap: () => context.go(
                      '/sellers/${widget.sellerId}/customers/${customer.id}',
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
}
