import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:moneta_ui/shared/dates.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    await initializeDateFormatting('en');
  });

  final instant = DateTime.utc(2026, 3, 9, 15, 30);

  test('given a date in Portuguese, when formatted, then day before month', () {
    expect(formatDate(instant, 'pt_BR'), '09/03/2026');
  });

  test('given a date in English, when formatted, then month before day', () {
    expect(formatDate(instant, 'en'), '3/9/2026');
  });

  test(
    'given a UTC instant, when formatted, then it is shown in local time',
    () {
      expect(formatDate(instant, 'en'), formatDate(instant.toLocal(), 'en'));
    },
  );
}
