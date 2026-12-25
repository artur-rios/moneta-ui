import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/card_setup.dart';
import '../domain/customer_records.dart';
import 'card_text.dart';

/// UC-31 step 6: the customer picks, among their usable saved methods, the one a subscription charges first and,
/// optionally, a different one it charges second. It closes with what the API answered.
class ChooseMethodsDialog extends ConsumerStatefulWidget {
  const ChooseMethodsDialog({
    required this.subscription,
    required this.methods,
    super.key,
  });

  final CustomerSubscription subscription;
  final List<CustomerMethod> methods;

  @override
  ConsumerState<ChooseMethodsDialog> createState() =>
      _ChooseMethodsDialogState();
}

class _ChooseMethodsDialogState extends ConsumerState<ChooseMethodsDialog> {
  late String? _default = _usable(widget.subscription.defaultMethod?.id);
  late String? _backup = _usable(widget.subscription.backupMethod?.id);
  bool _busy = false;

  List<CustomerMethod> get _choices => [
    for (final method in widget.methods)
      if (method.usable) method,
  ];

  String? _usable(String? id) =>
      _choices.any((method) => method.id == id) ? id : null;

  Future<void> _save() async {
    final defaultId = _default;
    if (defaultId == null) {
      return;
    }
    setState(() => _busy = true);
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .chooseMethods(
          widget.subscription.id,
          defaultMethodId: defaultId,
          backupMethodId: _backup,
        );
    if (mounted) {
      Navigator.of(context).pop(outcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choices = _choices;
    return BifrostDialogLayout(
      size: BifrostDialogSize.confirmation,
      title: l10n.chooseMethodsTitle(widget.subscription.productName),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            key: const Key('choose-default'),
            isExpanded: true,
            initialValue: _default,
            decoration: InputDecoration(labelText: l10n.chooseMethodsDefault),
            items: [
              for (final method in choices)
                DropdownMenuItem(
                  value: method.id,
                  child: Text(cardText(l10n, method)),
                ),
            ],
            onChanged: (id) => setState(() {
              _default = id;
              if (_backup == id) {
                _backup = null;
              }
            }),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            key: const Key('choose-backup'),
            isExpanded: true,
            initialValue: _backup,
            decoration: InputDecoration(labelText: l10n.chooseMethodsBackup),
            items: [
              DropdownMenuItem<String?>(
                child: Text(l10n.chooseMethodsNoBackup),
              ),
              for (final method in choices)
                if (method.id != _default)
                  DropdownMenuItem<String?>(
                    value: method.id,
                    child: Text(cardText(l10n, method)),
                  ),
            ],
            onChanged: (id) => setState(() => _backup = id),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('choose-methods-save'),
          onPressed: _busy || _default == null ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// What the customer is told once the dialog closes.
String methodChoiceMessage(AppLocalizations l10n, MethodChoice outcome) =>
    switch (outcome) {
      MethodsChosen() => l10n.chooseMethodsSaved,
      MethodsRefused(problem: MethodChoiceProblem.backupSameAsDefault) =>
        l10n.chooseMethodsSameCard,
      MethodsRefused(problem: MethodChoiceProblem.brazilianCard) =>
        l10n.chooseMethodsBrazilianCard,
      MethodsRefused(problem: MethodChoiceProblem.currencyNotTaken) =>
        l10n.chooseMethodsCurrencyNotTaken,
      MethodsRefused(problem: MethodChoiceProblem.unusable) =>
        l10n.chooseMethodsUnusable,
      MethodsRefused(problem: MethodChoiceProblem.canceled) =>
        l10n.addCardCanceled,
      MethodsUnavailable() => l10n.chooseMethodsUnavailable,
    };
