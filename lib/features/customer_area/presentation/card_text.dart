import '../../../app/l10n/app_localizations.dart';
import '../domain/customer_records.dart';

/// A card brand as people write it: `visa` → `Visa`.
String cardBrand(String? brand) => brand == null || brand.isEmpty
    ? ''
    : '${brand[0].toUpperCase()}${brand.substring(1)}';

/// A card's expiry, stored `YYYY-MM`, as cards print it: `12/2030`.
String cardExpiry(String? expiry) {
  final parts = (expiry ?? '').split('-');
  return parts.length == 2 ? '${parts[1]}/${parts[0]}' : expiry ?? '';
}

/// A saved method as the customer area names it: `Visa •••• 4242, expires 12/2030`.
String cardText(AppLocalizations l10n, CustomerMethod method) =>
    method.kind == 'Card'
    ? l10n.customerAreaCardDetails(
        cardBrand(method.cardBrand),
        method.cardLast4 ?? '',
        cardExpiry(method.cardExpiry),
      )
    : method.kind;
