import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'locales.dart';
import 'router.dart';
import 'theme.dart';

/// Moneta's web app: the checkout, the customer area and the seller area, in Portuguese (Brazil) and English.
class MonetaApp extends ConsumerWidget {
  const MonetaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    theme: MonetaTheme.light(),
    darkTheme: MonetaTheme.dark(),
    routerConfig: ref.watch(routerProvider),
    supportedLocales: MonetaLocales.supported,
    localeListResolutionCallback: MonetaLocales.resolve,
    // Material's delegates bring the widgets' and Cupertino's with them.
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
  );
}
