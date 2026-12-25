import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/session/session_controller.dart';
import '../../../shared/widgets/flush.dart';

/// The platform pages' header: their section, a link to each, and signing out.
class PlatformHeader extends ConsumerWidget {
  const PlatformHeader({super.key});

  static const invitationsPath = '/platform/seller-invitations';
  static const sellersPath = '/platform/sellers';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // The section on its own line, then its links, each line's first label on the keyline under it.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.platformTitle, style: text.labelLarge),
        Flush(
          start: true,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                key: const Key('platform-invitations'),
                onPressed: () => context.go(invitationsPath),
                child: Text(l10n.sellerInvitationsTitle),
              ),
              TextButton(
                key: const Key('platform-sellers'),
                onPressed: () => context.go(sellersPath),
                child: Text(l10n.platformSellersTitle),
              ),
              TextButton(
                onPressed: () =>
                    unawaited(ref.read(sessionProvider.notifier).signOut()),
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
