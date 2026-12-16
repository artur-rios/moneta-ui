import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'responsive_page.dart';

/// What an address no page has shows.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          onPressed: () => context.go('/'),
          child: Text(l10n.goHome),
        ),
      ],
    );
  }
}
