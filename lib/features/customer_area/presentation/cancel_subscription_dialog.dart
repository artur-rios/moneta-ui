import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/dates.dart';
import '../domain/customer_records.dart';

/// UC-29 step 1: when to cancel. Pops with `true` for now, `false` for the end of the period, or nothing to keep
/// the subscription. A suspended subscription gives no access to keep, so it can only end now (AF-03).
class CancelSubscriptionDialog extends StatelessWidget {
  const CancelSubscriptionDialog({required this.subscription, super.key});

  final CustomerSubscription subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final end = subscription.currentPeriodEnd;
    final suspended = subscription.state == 'Suspended';

    return BifrostDialogLayout(
      title: l10n.customerCancelTitle,
      size: BifrostDialogSize.confirmation,
      content: Text(
        suspended || end == null
            ? l10n.customerCancelSuspendedNote
            : l10n.customerCancelNote(formatDate(end, locale)),
      ),
      actions: [
        TextButton(
          key: const Key('customer-cancel-keep'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.customerCancelKeep),
        ),
        if (!suspended && end != null)
          TextButton(
            key: const Key('customer-cancel-at-period-end'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.customerCancelAtPeriodEnd),
          ),
        FilledButton(
          key: const Key('customer-cancel-now'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.customerCancelNow),
        ),
      ],
    );
  }
}
