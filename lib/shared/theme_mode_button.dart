import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n/app_localizations.dart';
import 'theme_mode.dart';

/// System, Light or Dark: one icon button whose glyph is the current mode, opening a menu of the three.
///
/// A menu rather than Bifrost's three-segment control, which is too wide for a toolbar beside a page's own
/// controls. Material's [MenuAnchor] because Bifrost themes it (its focus overlay included) and builds its items
/// only while it is open. As in Bifrost's control, the current mode's glyph is filled and the others outlined; the
/// current entry also carries a check, and is announced as the checked one.
class ThemeModeButton extends ConsumerWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(themeModeProvider);

    Widget entry(ThemeMode mode, String label) {
      final chosen = mode == current;
      return MenuItemButton(
        key: Key('theme-mode-${mode.name}'),
        leadingIcon: Icon(chosen ? _filled(mode) : _outlined(mode)),
        trailingIcon: chosen ? const Icon(Icons.check) : null,
        onPressed: () => ref.read(themeModeProvider.notifier).choose(mode),
        // Merged into the item's own node: assistive technology reads the entries as a group of three, one checked.
        child: Semantics(
          checked: chosen,
          inMutuallyExclusiveGroup: true,
          child: Text(label),
        ),
      );
    }

    return MenuAnchor(
      menuChildren: [
        entry(ThemeMode.system, l10n.themeModeSystem),
        entry(ThemeMode.light, l10n.themeModeLight),
        entry(ThemeMode.dark, l10n.themeModeDark),
      ],
      builder: (context, menu, _) => IconButton(
        key: const Key('theme-mode'),
        tooltip: l10n.themeModeTooltip,
        icon: Icon(_filled(current)),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }

  static IconData _filled(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto,
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
  };

  static IconData _outlined(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto_outlined,
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
  };
}
