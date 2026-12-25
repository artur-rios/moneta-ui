import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/money.dart';
import '../domain/customer_records.dart';

/// What the customer chose to pay an overdue bill with (UC-30): one of their saved cards, or a new one on the bill's
/// page.
sealed class BillPaymentChoice {
  const BillPaymentChoice();
}

class PayWithSavedCard extends BillPaymentChoice {
  const PayWithSavedCard(this.methodId);

  final String methodId;
}

class PayWithNewCard extends BillPaymentChoice {
  const PayWithNewCard();
}

/// UC-30: the customer's saved cards, and a new card, to pay [bill] with: a list of options in a dialog, and in a
/// bottom sheet on a phone, opened by `showBifrostDialogRoute` with [BifrostDialogSize.confirmation].
class PayBillDialog extends StatelessWidget {
  const PayBillDialog({required this.bill, required this.cards, super.key});

  final CustomerBill bill;
  final List<CustomerMethod> cards;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final title = l10n.customerBillPayTitle(
      formatMoney(bill.total, bill.currency, locale),
    );
    final options = <(Key, String, BillPaymentChoice)>[
      for (final card in cards)
        (
          Key('pay-with-${card.id}'),
          [
            _brand(card.cardBrand),
            '•••• ${card.cardLast4 ?? ''}',
            ?card.cardExpiry,
          ].join(' · '),
          PayWithSavedCard(card.id),
        ),
      (
        const Key('pay-with-new-card'),
        l10n.customerBillPayNewCard,
        const PayWithNewCard(),
      ),
    ];

    if (context.bifrostWindowClass == BifrostWindowClass.compact) {
      // A row per option, a whole touch target tall, on the sheet's keyline.
      return BifrostDialogLayout(
        title: title,
        size: BifrostDialogSize.confirmation,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (key, label, choice) in options)
              ListTile(
                key: key,
                contentPadding: EdgeInsets.zero,
                title: Text(label),
                onTap: () => Navigator.of(context).pop(choice),
              ),
          ],
        ),
      );
    }
    return SimpleDialog(
      title: Text(title),
      children: [
        for (final (key, label, choice) in options)
          SimpleDialogOption(
            key: key,
            onPressed: () => Navigator.of(context).pop(choice),
            child: Text(label),
          ),
      ],
    );
  }

  static String _brand(String? brand) => brand == null || brand.isEmpty
      ? ''
      : '${brand[0].toUpperCase()}${brand.substring(1)}';
}
