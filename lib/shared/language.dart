import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n/app_localizations.dart';
import '../app/locales.dart';
import 'preferences.dart';

/// The language the person chose with [LanguageSwitch], kept between visits; null follows the browser (FR-EM-04).
final languageProvider = NotifierProvider<LanguageController, Locale?>(
  LanguageController.new,
);

class LanguageController extends Notifier<Locale?> {
  @override
  Locale? build() => switch (ref.read(preferencesProvider).read(languageKey)) {
    'pt' => MonetaLocales.brazilianPortuguese,
    'en' => MonetaLocales.english,
    _ => null,
  };

  Future<void> choose(Locale locale) async {
    state = locale;
    await ref.read(preferencesProvider).write(languageKey, locale.languageCode);
  }
}

/// Português | English: the page's language, whatever the browser's.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: 'pt', label: Text(l10n.languagePortuguese)),
        ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
      ],
      selected: {current == 'pt' ? 'pt' : 'en'},
      onSelectionChanged: (chosen) => ref
          .read(languageProvider.notifier)
          .choose(
            chosen.single == 'pt'
                ? MonetaLocales.brazilianPortuguese
                : MonetaLocales.english,
          ),
    );
  }
}
