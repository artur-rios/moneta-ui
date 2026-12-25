import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/countries.dart';
import '../../../shared/dates.dart';
import '../../../shared/widgets/state_heading.dart';
import '../domain/platform_seller.dart';
import 'platform_header.dart';
import 'platform_sellers_controller.dart';

/// Platform → Sellers (UC-03): the platform admin sees each seller's state, creation date and team size, and nothing
/// inside it, and suspends or reactivates it.
class PlatformSellersScreen extends ConsumerWidget {
  const PlatformSellersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sellers = ref.watch(platformSellersControllerProvider);

    return ResponsivePage(
      title: l10n.platformSellersTitle,
      width: PageWidth.list,
      children: [
        const PlatformHeader(),
        const SizedBox(height: 8),
        Text(l10n.platformSellersIntro, style: text.bodyLarge),
        const SizedBox(height: 24),
        switch (sellers) {
          AsyncData(:final value) when value.isEmpty => Text(l10n.noSellers),
          AsyncData(:final value) => Column(
            children: [for (final seller in value) _SellerTile(seller: seller)],
          ),
          AsyncError() => Row(
            children: [
              Expanded(child: Text(l10n.listUnavailable)),
              TextButton(
                onPressed: () =>
                    ref.invalidate(platformSellersControllerProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

class _SellerTile extends ConsumerWidget {
  const _SellerTile({required this.seller});

  final PlatformSeller seller;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final suspending = seller.active;
    final action = suspending ? l10n.suspend : l10n.reactivate;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          suspending
              ? l10n.suspendTitle(seller.name)
              : l10n.reactivateTitle(seller.name),
        ),
        content: Text(
          suspending
              ? l10n.suspendBody(seller.name)
              : l10n.reactivateBody(seller.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) {
      return;
    }
    final problem = await ref
        .read(platformSellersControllerProvider.notifier)
        .setActive(seller.id, active: !suspending);
    if (!context.mounted) {
      return;
    }
    final message = switch (problem) {
      null when suspending => l10n.sellerWasSuspended(seller.name),
      null => l10n.sellerWasReactivated(seller.name),
      SellerStateProblem.notFound => l10n.sellerNotFound,
      SellerStateProblem.alreadySuspended => l10n.sellerAlreadySuspended,
      SellerStateProblem.alreadyActive => l10n.sellerAlreadyActive,
      SellerStateProblem.unavailable => l10n.requestUnavailable,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final details = [
      countryName(seller.country, locale.languageCode),
      l10n.memberCount(seller.members),
      l10n.createdOn(formatDate(seller.createdAt, locale.toLanguageTag())),
    ];
    return ListTile(
      key: Key('seller-${seller.id}'),
      contentPadding: EdgeInsets.zero,
      title: StateHeading(
        text: seller.name,
        state: seller.active ? l10n.stateActive : l10n.sellerSuspended,
        tone: seller.active ? BifrostTone.success : BifrostTone.error,
      ),
      subtitle: Text(details.join(' · ')),
      trailing: TextButton(
        onPressed: () => _change(context, ref),
        child: Text(seller.active ? l10n.suspend : l10n.reactivate),
      ),
    );
  }
}
