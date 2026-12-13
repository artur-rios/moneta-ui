import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// The currencies Moneta charges in, with the digits of their minor unit: BRL in Brazil, USD elsewhere.
const Map<String, int> _minorUnitDigits = {'BRL': 2, 'USD': 2};

/// An amount the API sent in minor units (centavos, cents), as an exact decimal: money is never a `double`.
Decimal moneyAmount(int minorUnits, String currency) =>
    (Decimal.fromInt(minorUnits) /
            Decimal.fromInt(10).pow(_digits(currency)).toDecimal())
        .toDecimal();

/// [minorUnits] of [currency] as the [locale] writes money: `R$ 1.234,56` in Portuguese, `$1,234.56` in English.
///
/// Exact for any `int`: the whole part is formatted as an integer and the fraction is written digit by digit, so
/// nothing passes through floating point.
String formatMoney(int minorUnits, String currency, String locale) {
  final digits = _digits(currency);
  final format = NumberFormat.simpleCurrency(
    locale: locale,
    name: currency,
    decimalDigits: digits,
  );
  final magnitude = BigInt.from(minorUnits).abs();
  final scale = BigInt.from(10).pow(digits);
  final whole = magnitude ~/ scale;
  final fraction = (magnitude % scale).toString().padLeft(digits, '0');

  // The integer part, formatted with a zero fraction whose digits are then replaced: this keeps the locale's
  // grouping and the symbol's place, before or after the number.
  final zeros = '${format.symbols.DECIMAL_SEP}${'0' * digits}';
  final formatted = format.format(whole.toInt());
  final at = formatted.lastIndexOf(zeros);
  final written = digits == 0 || at < 0
      ? formatted
      : '${formatted.substring(0, at)}${format.symbols.DECIMAL_SEP}$fraction${formatted.substring(at + zeros.length)}';

  return minorUnits < 0 ? '-$written' : written;
}

int _digits(String currency) =>
    _minorUnitDigits[currency] ??
    (throw ArgumentError.value(
      currency,
      'currency',
      'is not a currency Moneta uses',
    ));
