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

/// UC-30: the customer's saved cards, and a new card, to pay [bill] with.
class PayBillDialog extends StatelessWidget {
  const PayBillDialog({required this.bill, required this.cards, super.key});

  final CustomerBill bill;
  final List<CustomerMethod> cards;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return SimpleDialog(
      title: Text(
        l10n.customerBillPayTitle(
          formatMoney(bill.total, bill.currency, locale),
        ),
      ),
      children: [
        for (final card in cards)
          SimpleDialogOption(
            key: Key('pay-with-${card.id}'),
            onPressed: () =>
                Navigator.of(context).pop(PayWithSavedCard(card.id)),
            child: Text(
              [
                _brand(card.cardBrand),
                '•••• ${card.cardLast4 ?? ''}',
                ?card.cardExpiry,
              ].join(' · '),
            ),
          ),
        SimpleDialogOption(
          key: const Key('pay-with-new-card'),
          onPressed: () => Navigator.of(context).pop(const PayWithNewCard()),
          child: Text(l10n.customerBillPayNewCard),
        ),
      ],
    );
  }

  static String _brand(String? brand) => brand == null || brand.isEmpty
      ? ''
      : '${brand[0].toUpperCase()}${brand.substring(1)}';
}
