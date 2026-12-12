import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'responsive_page.dart';

/// The app's root: what Moneta is. The seller area and the customer area take over from here as they arrive.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ResponsivePage(
      children: [
        Text(l10n.appTitle, style: text.displaySmall),
        const SizedBox(height: 8),
        Text(l10n.tagline, style: text.titleLarge),
        const SizedBox(height: 16),
        Text(l10n.homeIntro, style: text.bodyLarge),
      ],
    );
  }
}
