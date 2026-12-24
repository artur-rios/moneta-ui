import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/dates.dart';
import '../domain/customers.dart';

/// UC-29 step 1 in the seller area: when an Owner or Admin cancels a customer's subscription. At the end of the period
/// is the default; now ends the customer's access at once and voids the open bills (step 3). Pops with `true` for
/// now, `false` for the end of the period, or nothing to keep the subscription.
///
/// Only now is offered for a Suspended subscription, which has no access to keep (AF-03), and for one already set to
/// end with its period.
class SellerCancelSubscriptionDialog extends StatefulWidget {
  const SellerCancelSubscriptionDialog({required this.subscription, super.key});

  final CustomerPageSubscription subscription;

  @override
  State<SellerCancelSubscriptionDialog> createState() =>
      _SellerCancelSubscriptionDialogState();
}

class _SellerCancelSubscriptionDialogState
    extends State<SellerCancelSubscriptionDialog> {
  late final DateTime? _periodEnd = switch (widget.subscription) {
    CustomerPageSubscription(state: 'Suspended') => null,
    CustomerPageSubscription(cancellationPending: true) => null,
    CustomerPageSubscription(:final currentPeriodEnd) => currentPeriodEnd,
  };

  late bool _immediately = _periodEnd == null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final subscription = widget.subscription;
    final note = switch ((subscription.state, subscription.currentPeriodEnd)) {
      ('Suspended', _) => l10n.customerCancelSuspendedNote,
      (_, final end?) when subscription.cancellationPending =>
        l10n.sellerCancelPendingNote(formatDate(end, locale)),
      _ => null,
    };

    return AlertDialog(
      title: Text(l10n.customerCancelTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note != null) ...[Text(note), const SizedBox(height: 8)],
            RadioGroup<bool>(
              groupValue: _immediately,
              onChanged: (value) =>
                  setState(() => _immediately = value ?? _immediately),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_periodEnd case final end?)
                    RadioListTile<bool>(
                      key: const Key('seller-cancel-at-period-end'),
                      value: false,
                      title: Text(
                        l10n.sellerCancelAtPeriodEnd(formatDate(end, locale)),
                      ),
                      subtitle: Text(l10n.sellerCancelAtPeriodEndNote),
                    ),
                  RadioListTile<bool>(
                    key: const Key('seller-cancel-now'),
                    value: true,
                    title: Text(l10n.sellerCancelNow),
                    subtitle: Text(l10n.sellerCancelNowNote),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('seller-cancel-keep'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.customerCancelKeep),
        ),
        FilledButton(
          key: const Key('seller-cancel-confirm'),
          onPressed: () => Navigator.of(context).pop(_immediately),
          child: Text(l10n.customerCancelSubscription),
        ),
      ],
    );
  }
}
