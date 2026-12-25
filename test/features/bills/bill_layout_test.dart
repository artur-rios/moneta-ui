import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _id = 'b0ffee00-0000-4000-8000-000000000001';
const _api = '/api/bills/$_id';
const _summary = Key('bill-summary');

Map<String, Object?> _bill({String state = 'Open'}) => {
  'id': _id,
  'state': state,
  'payable': state == 'Open',
  'sellerName': 'Alpha',
  'productName': 'Pro',
  'subscriptionState': 'PastDue',
  'currency': 'BRL',
  'total': 5000,
  'dueAt': '2027-04-10T12:00:00Z',
  'periodStart': '2027-04-10T12:00:00Z',
  'periodEnd': '2027-05-10T12:00:00Z',
  'lines': [
    {'description': 'Pro', 'quantity': 1, 'amount': 5000},
  ],
};

Future<void> _pump(WidgetTester tester, String state, Size size) => pumpApp(
  tester,
  FakeApi()..on(
    'GET $_api',
    FakeResponse(200, envelope({'bill': _bill(state: state)})),
  ),
  at: '/bills/$_id',
  size: size,
);

void main() {
  testWidgets(
    'given an overdue bill in a desktop window, when opened, then its summary is beside the pay button, on its right, and the button spans its column',
    (tester) async {
      await _pump(tester, 'Open', const Size(1440, 900));

      final summary = tester.getRect(find.byKey(_summary));
      final pay = tester.getRect(find.byKey(const Key('bill-pay-by-card')));
      expect(summary.left, greaterThan(pay.right));
      expect(summary.top, tester.getRect(find.text('Your bill')).top);
      expect(pay.width, BifrostSizes.formMax);
    },
  );

  testWidgets(
    'given an overdue bill in a tablet window, when opened, then its summary is above the pay button',
    (tester) async {
      await _pump(tester, 'Open', const Size(768, 1024));

      final summary = tester.getRect(find.byKey(_summary));
      final pay = tester.getRect(find.byKey(const Key('bill-pay-by-card')));
      expect(summary.bottom, lessThan(pay.top));
      expect(pay.width, summary.width);
    },
  );

  testWidgets(
    'given a paid bill in a desktop window, when opened, then its message stays in a column a form wide',
    (tester) async {
      await _pump(tester, 'Paid', const Size(1440, 900));

      expect(
        tester.getSize(find.byType(BifrostPanel)).width,
        BifrostSizes.formMax,
      );
      expect(find.byKey(const Key('bill-paid')), findsOneWidget);
    },
  );
}
