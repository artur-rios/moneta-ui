import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/session/customer_session_controller.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/card_setup.dart';
import '../domain/customer_records.dart';
import 'card_text.dart';
import 'customer_area_screen.dart';

/// UC-32: the customer's saved cards, each of which they may remove.
class SavedMethodsSection extends ConsumerWidget {
  const SavedMethodsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(customerMethodsProvider)) {
      AsyncData(:final value) when value.isEmpty => Text(
        l10n.customerMethodsNone,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final method in value) _MethodTile(method: method)],
      ),
      AsyncError() => Text(l10n.requestUnavailable),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _MethodTile extends ConsumerWidget {
  const _MethodTile({required this.method});

  final CustomerMethod method;

  /// Steps 1 to 4: asked once, removed, and the records read again.
  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showBifrostDialog<bool>(
      context: context,
      size: BifrostDialogSize.confirmation,
      title: l10n.customerMethodRemoveTitle(cardText(l10n, method)),
      content: (dialog) => Text(l10n.customerMethodRemoveBody),
      actions: (dialog) => [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('customer-method-remove-confirm'),
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(l10n.customerMethodRemove),
        ),
      ],
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .removeMethod(method.id);
    if (!context.mounted) {
      return;
    }
    if (outcome == MethodRemoval.sessionEnded) {
      unawaited(ref.read(customerSessionProvider.notifier).end());
      return;
    }
    ref
      ..invalidate(customerSubscriptionsProvider)
      ..invalidate(customerMethodsProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (outcome) {
          MethodRemoval.removed => l10n.customerMethodRemoved,
          MethodRemoval.notFound => l10n.customerMethodNotFound,
          _ => l10n.customerMethodRemoveUnavailable,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(cardText(l10n, method)),
      subtitle: method.usable ? null : Text(l10n.customerMethodUnusable),
      trailing: TextButton(
        key: Key('customer-method-remove-${method.id}'),
        onPressed: () => unawaited(_remove(context, ref)),
        child: Text(l10n.customerMethodRemove),
      ),
    );
  }
}
