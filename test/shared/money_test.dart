import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/money.dart';

void main() {
  group('formatMoney', () {
    test('given BRL minor units in Portuguese, when formatted, then reais with a comma', () {
      expect(formatMoney(123456, 'BRL', 'pt_BR'), 'R\$ 1.234,56');
    });

    test('given USD minor units in English, when formatted, then dollars with a point', () {
      expect(formatMoney(123456, 'USD', 'en'), '\$1,234.56');
    });

    test('given an amount beyond a double\'s exact range, when formatted, then every digit is kept', () {
      expect(
        formatMoney(9007199254740993, 'USD', 'en'),
        '\$90,071,992,547,409.93',
      );
    });

    test('given a negative amount under one unit, when formatted, then the sign is kept', () {
      expect(formatMoney(-50, 'BRL', 'pt_BR'), '-R\$ 0,50');
    });

    test('given zero, when formatted, then zero with its fraction', () {
      expect(formatMoney(0, 'USD', 'en'), '\$0.00');
    });

    test(
      'given minor units, when read as a decimal, then the amount is exact',
      () {
        expect(moneyAmount(1999, 'USD').toString(), '19.99');
      },
    );

    test(
      'given an unsupported currency, when formatted, then it is refused',
      () {
        expect(() => formatMoney(100, 'XYZ', 'en'), throwsArgumentError);
      },
    );
  });

  group('parseMoney', () {
    test('given an amount with a dot, a comma or no fraction, when parsed, then it is in minor units', () {
      expect(parseMoney('49.90', 'BRL'), 4990);
      expect(parseMoney(' 49,9 ', 'BRL'), 4990);
      expect(parseMoney('12', 'USD'), 1200);
    });

    test('given blank text, letters, three decimals or a thousands separator, when parsed, then it is null', () {
      expect(parseMoney('', 'BRL'), isNull);
      expect(parseMoney('abc', 'BRL'), isNull);
      expect(parseMoney('1.999', 'USD'), isNull);
      expect(parseMoney('1.234,56', 'BRL'), isNull);
    });

    test('given minor units, when written for editing, then parsing gives them back', () {
      expect(editableMoney(4990, 'BRL'), '49.90');
      expect(parseMoney(editableMoney(7, 'USD'), 'USD'), 7);
    });
  });
}
