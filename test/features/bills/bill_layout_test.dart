import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';

import '../../support/fake_api.dart';
import '../../support/fake_stripe.dart';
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
    "given Stripe's fields shown in a desktop window, when the window narrows to a tablet's and widens again, then the page element holding Stripe's frame is the one first created",
    (tester) async {
      final stripe = FakeStripe();
      addTearDown(stripe.dispose);
      await pumpApp(
        tester,
        FakeApi()
          ..on('GET $_api', FakeResponse(200, envelope({'bill': _bill()})))
          ..on(
            'POST $_api/card-entry',
            FakeResponse(
              200,
              envelope({
                'bill': _bill(),
                'cardEntry': {
                  'company': 'stripe',
                  'clientKey': 'pk_test',
                  'clientData': {'mode': 'payment'},
                  'mode': 'Pay',
                  'amount': 5000,
                  'currency': 'BRL',
                },
                'customerAction': null,
              }),
            ),
          ),
        at: '/bills/$_id',
        size: const Size(1440, 900),
        overrides: [
          cardFieldsProvider.overrideWithValue((company) => stripe.fields()),
        ],
      );
      await tester.tap(find.byKey(const Key('bill-pay-by-card')));
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpAndSettle();
      final hostsWhenNarrow = stripe.hosts;
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpAndSettle();

      expect(hostsWhenNarrow, 1);
      expect(stripe.hosts, 1);
      expect(stripe.mounts, hasLength(1));
      expect(stripe.destroyed, 0);
      expect(find.byKey(const Key('bill-pay')), findsOneWidget);
    },
  );

  testWidgets(
    "given Stripe's fields shown on a phone, when the phone turns to landscape and back, then the page element holding Stripe's frame is the one first created",
    (tester) async {
      final stripe = FakeStripe();
      addTearDown(stripe.dispose);
      await pumpApp(
        tester,
        FakeApi()
          ..on('GET $_api', FakeResponse(200, envelope({'bill': _bill()})))
          ..on(
            'POST $_api/card-entry',
            FakeResponse(
              200,
              envelope({
                'bill': _bill(),
                'cardEntry': {
                  'company': 'stripe',
                  'clientKey': 'pk_test',
                  'clientData': {'mode': 'payment'},
                  'mode': 'Pay',
                  'amount': 5000,
                  'currency': 'BRL',
                },
                'customerAction': null,
              }),
            ),
          ),
        at: '/bills/$_id',
        size: const Size(360, 760),
        overrides: [
          cardFieldsProvider.overrideWithValue((company) => stripe.fields()),
        ],
      );
      await tester.ensureVisible(find.byKey(const Key('bill-pay-by-card')));
      await tester.tap(find.byKey(const Key('bill-pay-by-card')));
      await tester.pumpAndSettle();
      expect(stripe.hosts, 1);

      for (final size in const [Size(760, 360), Size(360, 760)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();

        expect(stripe.hosts, 1, reason: '$size');
        expect(stripe.mounts, hasLength(1), reason: '$size');
        expect(stripe.destroyed, 0, reason: '$size');
        expect(find.byKey(const Key('bill-pay')), findsOneWidget);
      }
    },
  );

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
