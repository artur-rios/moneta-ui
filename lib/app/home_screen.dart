import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/sellers/presentation/seller_home_screen.dart';
import '../shared/session/sellers.dart';
import '../shared/session/session_controller.dart';
import 'l10n/app_localizations.dart';
import 'responsive_page.dart';
import 'router.dart';

/// The app's root: what Moneta is, and, for someone signed in, the sellers they may act in (FR-AU-04) and, for the
/// platform admin, the platform pages.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    return ResponsivePage(
      children: [
        Text(l10n.appTitle, style: text.displaySmall),
        const SizedBox(height: 8),
        Text(l10n.tagline, style: text.titleLarge),
        const SizedBox(height: 16),
        if (session == null)
          Text(l10n.homeIntro, style: text.bodyLarge)
        else ...[
          if (session.isPlatformAdmin)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.sellerInvitationsTitle),
              subtitle: Text(l10n.platformTitle),
              onTap: () => context.go(sellerInvitationsPath),
            ),
          if (session.isPlatformAdmin)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.platformSellersTitle),
              subtitle: Text(l10n.platformTitle),
              onTap: () => context.go(platformSellersPath),
            ),
          const _MySellers(),
        ],
      ],
    );
  }
}

class _MySellers extends ConsumerWidget {
  const _MySellers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    return switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) when value.isEmpty => Text(
        l10n.noSellersYet,
        style: text.bodyLarge,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.yourSellers, style: text.titleMedium),
          for (final seller in value)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(seller.name),
              subtitle: Text(membershipLine(l10n, seller, language)),
              onTap: () => context.go('/sellers/${seller.id}'),
            ),
        ],
      ),
      AsyncError() => Text(l10n.sellersUnavailable),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
