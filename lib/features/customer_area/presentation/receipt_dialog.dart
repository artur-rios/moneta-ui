import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/dates.dart';
import '../../../shared/money.dart';
import '../domain/customer_records.dart';
import 'card_text.dart';

/// UC-36 step 2: a paid bill's receipt, as it was on the day it was paid (FR-IV-04).
class ReceiptDialog extends StatelessWidget {
  const ReceiptDialog({required this.receipt, super.key});

  final CustomerReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    String money(int amount) => formatMoney(amount, receipt.currency, locale);
    String party(String name, String? taxNumber) =>
        taxNumber == null ? name : l10n.receiptParty(name, taxNumber);

    return AlertDialog(
      key: const Key('customer-receipt'),
      title: Text(l10n.receiptNumber(receipt.number)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.receiptPaidOn(formatDate(receipt.paidAt, locale))),
            const SizedBox(height: 8),
            Text(party(receipt.sellerName, receipt.sellerTaxNumber)),
            Text(party(receipt.customerName, receipt.customerTaxNumber)),
            const SizedBox(height: 8),
            for (final line in receipt.lines)
              Text(
                l10n.receiptLine(
                  line.description,
                  line.quantity,
                  money(line.amount),
                ),
              ),
            Text(
              l10n.receiptTotal(money(receipt.total)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (receipt.cardLast4 case final last4?)
              Text(
                l10n.receiptPaidWith(
                  '${cardBrand(receipt.cardBrand)} •••• $last4',
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
