import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/countries.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/session/session_controller.dart';
import '../../../shared/widgets/notice.dart';

/// A seller's area (UC-02 step 7): the seller the member acts in, the others they may switch to (AF-07), and what to
/// set up first: a payment account (UC-08) and an integration (UC-13).
class SellerHomeScreen extends ConsumerStatefulWidget {
  const SellerHomeScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<SellerHomeScreen> createState() => _SellerHomeScreenState();
}

class _SellerHomeScreenState extends ConsumerState<SellerHomeScreen> {
  @override
  void initState() {
    super.initState();
    _choose();
  }

  @override
  void didUpdateWidget(SellerHomeScreen old) {
    super.didUpdateWidget(old);
    if (old.sellerId != widget.sellerId) {
      _choose();
    }
  }

  /// Opening a seller's area is choosing it; the choice is written once the frame is built, never during it.
  void _choose() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      unawaited(
        ref.read(actingSellerProvider.notifier).choose(widget.sellerId),
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sellers = ref.watch(mySellersProvider);

    final seller = switch (sellers) {
      AsyncData(:final value) =>
        value.where((s) => s.id == widget.sellerId).firstOrNull,
      _ => null,
    };

    return ResponsivePage(
      title: seller?.name,
      subtitle: switch (seller) {
        final seller? => membershipLine(
          l10n,
          seller,
          Localizations.localeOf(context).languageCode,
        ),
        null => null,
      },
      actions: [
        if (sellers case AsyncData(:final value)
            when seller != null && value.length > 1)
          _switcher(context, l10n, seller, value),
        TextButton(
          onPressed: () =>
              unawaited(ref.read(sessionProvider.notifier).signOut()),
          child: Text(l10n.signOut),
        ),
      ],
      children: [
        switch (sellers) {
          AsyncData(:final value) => _body(context, l10n, text, value),
          AsyncError() => Text(l10n.sellersUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  /// The other sellers the member may act in (AF-07).
  Widget _switcher(
    BuildContext context,
    AppLocalizations l10n,
    SellerMembership seller,
    List<SellerMembership> sellers,
  ) => DropdownMenu<String>(
    key: const Key('seller-switcher'),
    label: Text(l10n.chooseSeller),
    initialSelection: seller.id,
    onSelected: (id) {
      if (id != null && id != seller.id) {
        context.go('/sellers/$id');
      }
    },
    dropdownMenuEntries: [
      for (final other in sellers)
        DropdownMenuEntry(value: other.id, label: other.name),
    ],
  );

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme text,
    List<SellerMembership> sellers,
  ) {
    final seller = sellers.where((s) => s.id == widget.sellerId).firstOrNull;
    if (seller == null) {
      return Text(l10n.notAMember, style: text.titleMedium);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!seller.active) ...[
          // UC-03 AF-06: a suspended seller is read-only to every member, and the page says why.
          Notice(
            key: const Key('seller-suspended'),
            message: l10n.sellerSuspendedReadOnly,
          ),
          const SizedBox(height: BifrostSpace.s16),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const Key('open-team'),
                onPressed: () => context.go('/sellers/${seller.id}/members'),
                child: Text(l10n.teamTitle),
              ),
              OutlinedButton(
                key: const Key('open-payment-accounts'),
                onPressed: () =>
                    context.go('/sellers/${seller.id}/payment-accounts'),
                child: Text(l10n.paymentAccountsTitle),
              ),
              OutlinedButton(
                key: const Key('open-customers'),
                onPressed: () => context.go('/sellers/${seller.id}/customers'),
                child: Text(l10n.customersTitle),
              ),
              OutlinedButton(
                key: const Key('open-reports'),
                onPressed: () => context.go('/sellers/${seller.id}/reports'),
                child: Text(l10n.reportsTitle),
              ),
              OutlinedButton(
                key: const Key('open-disputes'),
                onPressed: () => context.go('/sellers/${seller.id}/disputes'),
                child: Text(l10n.disputesTitle),
              ),
              OutlinedButton(
                key: const Key('open-manual-pix-payments'),
                onPressed: () =>
                    context.go('/sellers/${seller.id}/manual-pix-payments'),
                child: Text(l10n.manualPixPaymentsTitle),
              ),
              OutlinedButton(
                key: const Key('open-history'),
                onPressed: () => context.go('/sellers/${seller.id}/history'),
                child: Text(l10n.historyTitle),
              ),
              OutlinedButton(
                key: const Key('open-catalogue'),
                onPressed: () => context.go('/sellers/${seller.id}/catalogue'),
                child: Text(l10n.catalogueTitle),
              ),
              OutlinedButton(
                key: const Key('open-integrations'),
                onPressed: () =>
                    context.go('/sellers/${seller.id}/integrations'),
                child: Text(l10n.integrationsTitle),
              ),
              OutlinedButton(
                key: const Key('open-settings'),
                onPressed: () => context.go('/sellers/${seller.id}/settings'),
                child: Text(l10n.settingsTitle),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(l10n.sellerFirstSteps, style: text.titleMedium),
        const SizedBox(height: 8),
        _Suggestion(
          title: l10n.suggestPaymentAccount,
          body: l10n.suggestPaymentAccountBody,
        ),
        const SizedBox(height: BifrostSpace.s8),
        _Suggestion(
          title: l10n.suggestIntegration,
          body: l10n.suggestIntegrationBody,
        ),
      ],
    );
  }
}

/// "Owner · Brazil", and "· Suspended" while it is.
String membershipLine(
  AppLocalizations l10n,
  SellerMembership seller,
  String language,
) => [
  switch (seller.role) {
    SellerRole.owner => l10n.roleOwner,
    SellerRole.admin => l10n.roleAdmin,
    SellerRole.viewer => l10n.roleViewer,
  },
  countryName(seller.country, language),
  if (!seller.active) l10n.sellerSuspended,
].join(' · ');

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(title: Text(title), subtitle: Text(body)),
  );
}
