import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _pay = 'POST /api/customer-area/bills/b-1/payments';

Map<String, Object?> _method(String id, String last4) => {
  'id': id,
  'kind': 'Card',
  'cardBrand': 'visa',
  'cardLast4': last4,
  'cardExpiry': '2030-12',
  'state': 'Usable',
};

Map<String, Object?> _subscription() => {
  'id': 's-1',
  'state': 'PastDue',
  'productName': 'Pro',
  'priceId': 'p-1',
  'currency': 'BRL',
  'unitAmount': 5000,
  'interval': 'Monthly',
  'perSeat': false,
  'quantity': 1,
  'couponCode': null,
  'currentPeriodStart': '2027-03-10T12:00:00Z',
  'currentPeriodEnd': '2027-04-10T12:00:00Z',
  'trialEnd': null,
  'cancelAtPeriodEnd': false,
  'canceledAt': null,
  'suspendedAt': null,
  'nextChargeAt': null,
  'nextChargeAmount': null,
  'scheduledChange': null,
  'defaultMethod': _method('m-1', '4242'),
  'backupMethod': _method('m-2', '1881'),
};

Map<String, Object?> _bill({bool payable = true}) => {
  'id': 'b-1',
  'subscriptionId': 's-1',
  'reason': 'Renewal',
  'currency': 'BRL',
  'total': 5000,
  'dueAt': '2027-04-10T12:00:00Z',
  'state': 'Open',
  'paidAt': null,
  'periodStart': '2027-04-10T12:00:00Z',
  'periodEnd': '2027-05-10T12:00:00Z',
  'lines': [
    {'description': 'Pro', 'quantity': 1, 'amount': 5000},
  ],
  'payments': <Object?>[],
  'payable': payable,
};

Map<String, Object?> _paid(String state) => {
  'bill': {
    'id': 'b-1',
    'state': state,
    'payable': false,
    'sellerName': 'Shop',
    'productName': 'Pro',
    'subscriptionState': 'Active',
    'currency': 'BRL',
    'total': 5000,
    'dueAt': '2027-04-10T12:00:00Z',
    'periodStart': '2027-04-10T12:00:00Z',
    'periodEnd': '2027-05-10T12:00:00Z',
    'lines': <Object?>[],
  },
  'cardEntry': null,
  'customerAction': null,
};

FakeApi _api({bool payable = true}) => FakeApi()
  ..on(
    'GET /api/customer-area/subscriptions',
    FakeResponse(200, envelope([_subscription()])),
  )
  ..on(
    'GET /api/customer-area/bills',
    FakeResponse(200, envelope([_bill(payable: payable)])),
  )
  ..on(
    'GET /api/customer-area/details',
    FakeResponse(
      200,
      envelope({
        'name': 'Ada',
        'email': 'ada@example.com',
        'billingCountry': 'BR',
        'taxNumber': null,
      }),
    ),
  );

Future<void> _open(WidgetTester tester, FakeApi api) => pumpApp(
  tester,
  api,
  at: '/customer-area',
  customerStore: MemoryCustomerSessionStore(testCustomerSession()),
);

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// UC-30: the customer pays an overdue bill from the customer area.
void main() {
  testWidgets(
    'given an overdue bill, when the customer pays with a saved card, then the card is charged and it is said',
    (tester) async {
      final api = _api()..on(_pay, FakeResponse(200, envelope(_paid('Paid'))));
      await _open(tester, api);

      await _tap(tester, 'customer-bill-pay-b-1');
      expect(find.byKey(const Key('pay-with-m-1')), findsOneWidget);
      expect(find.text('Visa · •••• 1881 · 2030-12'), findsOneWidget);
      await _tap(tester, 'pay-with-m-2');

      final pay = api.requests.singleWhere((r) => r.method == 'POST');
      expect(pay.body, {'methodId': 'm-2'});
      expect(
        find.text('The bill is paid, and your subscription is active again.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a saved card that fails, when the customer pays, then why is said',
    (tester) async {
      for (final (status, error, said) in [
        (
          402,
          'The card was declined. Try another card.',
          'Your card was declined. Try another card.',
        ),
        (
          402,
          "Your bank asks you to confirm this card. Pay by typing the card's details instead.",
          'Your bank asks you to confirm this card. Pay with a new card and type its details.',
        ),
        (
          409,
          'This bill is paid; nothing is left to pay.',
          'This bill cannot be paid now. It may already be paid.',
        ),
        (
          503,
          'Card payment is unavailable right now. Try again later.',
          'The bill could not be paid right now. Try again later.',
        ),
      ]) {
        final api = _api()
          ..on(_pay, FakeResponse(status, envelope(null, errors: [error])));
        await _open(tester, api);

        await _tap(tester, 'customer-bill-pay-b-1');
        await _tap(tester, 'pay-with-m-1');

        expect(find.text(said), findsOneWidget, reason: error);
        ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
            .removeCurrentSnackBar();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'given an overdue bill, when the customer chooses a new card, then the bill page opens',
    (tester) async {
      final api = _api()
        ..on(
          'GET /api/bills/b-1',
          FakeResponse(
            200,
            envelope({
              'bill': {
                'id': 'b-1',
                'state': 'Open',
                'payable': true,
                'sellerName': 'Alpha',
                'productName': 'Pro',
                'subscriptionState': 'PastDue',
                'currency': 'BRL',
                'total': 5000,
                'dueAt': '2027-04-10T12:00:00Z',
                'periodStart': null,
                'periodEnd': null,
                'lines': <Object?>[],
              },
            }),
          ),
        );
      await _open(tester, api);

      await _tap(tester, 'customer-bill-pay-b-1');
      await _tap(tester, 'pay-with-new-card');

      expect(find.text('Your bill'), findsOneWidget);
      expect(find.byKey(const Key('bill-pay-by-card')), findsOneWidget);
    },
  );

  testWidgets(
    'given a bill that is not overdue, when the customer area shows it, then it offers no payment',
    (tester) async {
      await _open(tester, _api(payable: false));

      expect(find.byKey(const Key('customer-bill-b-1')), findsOneWidget);
      expect(find.byKey(const Key('customer-bill-pay-b-1')), findsNothing);
    },
  );
}
