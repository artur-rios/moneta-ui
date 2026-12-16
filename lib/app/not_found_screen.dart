import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/session/session_controller.dart';
import 'l10n/app_localizations.dart';
import 'public_home.dart';
import 'responsive_page.dart';
import 'router.dart';

/// What an address no page has shows. Its button goes to the app's home for someone signed in, and to the public home
/// page for anyone else (typically a customer with a broken link, for whom sign-in would be no use).
class NotFoundScreen extends ConsumerWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ResponsivePage(
      children: [
        Text(
          l10n.notFoundTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Text(l10n.notFoundBody),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => ref.read(sessionProvider) == null
              ? openPublicHome(ref)
              : context.go(homePath),
          child: Text(l10n.goHome),
        ),
      ],
    );
  }
}
