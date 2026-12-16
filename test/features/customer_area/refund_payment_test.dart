import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _refund = 'POST /api/customer-area/payments/pay-1/refund';

Map<String, Object?> _bill({String? refundOption = 'Automatic'}) => {
  'id': 'b-1',
  'subscriptionId': 's-1',
  'reason': 'Checkout',
  'currency': 'BRL',
  'total': 5000,
  'dueAt': '2027-03-10T12:00:00Z',
  'state': 'Paid',
  'paidAt': '2027-03-10T12:00:00Z',
  'periodStart': '2027-03-10T12:00:00Z',
  'periodEnd': '2027-04-10T12:00:00Z',
  'lines': [
    {'description': 'Pro', 'quantity': 1, 'amount': 5000},
  ],
  'payments': [
    {
      'id': 'pay-1',
      'method': 'Card',
      'amount': 5000,
      'state': 'Succeeded',
      'failureKind': null,
      'cardBrand': 'visa',
      'cardLast4': '4242',
      'createdAt': '2027-03-10T12:00:00Z',
      'settledAt': '2027-03-10T12:00:00Z',
      'refunds': <Object?>[],
      'refundOption': refundOption,
    },
  ],
  'payable': false,
};

Map<String, Object?> _refunded(String state) => {
  'refund': {
    'id': 'r-1',
    'paymentId': 'pay-1',
    'amount': 5000,
    'currency': 'BRL',
    'kind': 'Automatic',
    'state': state,
  },
};

FakeApi _api({String? refundOption = 'Automatic'}) => FakeApi()
  ..on('GET /api/customer-area/subscriptions', FakeResponse(200, envelope([])))
  ..on(
    'GET /api/customer-area/bills',
    FakeResponse(200, envelope([_bill(refundOption: refundOption)])),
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

int _refunds(FakeApi api) =>
    api.requests.where((x) => '${x.method} ${x.path}' == _refund).length;

/// UC-33: within 7 days of a payment, the customer gets it back from the customer area.
void main() {
  testWidgets(
    'given a payment of this week, when the customer asks for its refund and confirms, then it is refunded and said',
    (tester) async {
      final api = _api()
        ..on(_refund, FakeResponse(201, envelope(_refunded('Succeeded'))));
      await _open(tester, api);

      await _tap(tester, 'customer-payment-refund-pay-1');

      expect(find.textContaining('your subscription ends now'), findsOneWidget);

      await _tap(tester, 'customer-refund-confirm');

      expect(_refunds(api), 1);
      expect(find.text('Your payment was refunded.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the confirmation, when the customer keeps the payment, then nothing is asked',
    (tester) async {
      final api = _api();
      await _open(tester, api);

      await _tap(tester, 'customer-payment-refund-pay-1');
      await _tap(tester, 'customer-refund-keep');

      expect(_refunds(api), 0);
    },
  );

  testWidgets(
    'given the company confirms later, when the customer asks, then it says the refund is being confirmed',
    (tester) async {
      final api = _api()
        ..on(_refund, FakeResponse(202, envelope(_refunded('Pending'))));
      await _open(tester, api);

      await _tap(tester, 'customer-payment-refund-pay-1');
      await _tap(tester, 'customer-refund-confirm');

      expect(
        find.text(
          'Your refund was asked for; the payment company is confirming it.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a disputed payment, when the customer asks, then the refusal is said in their words',
    (tester) async {
      final api = _api()
        ..on(
          _refund,
          FakeResponse(
            409,
            envelope(
              null,
              errors: [
                'This payment is disputed with your bank, so it cannot be refunded here.',
              ],
            ),
          ),
        );
      await _open(tester, api);

      await _tap(tester, 'customer-payment-refund-pay-1');
      await _tap(tester, 'customer-refund-confirm');

      expect(
        find.text(
          "This payment is disputed with your bank, so it can't be refunded here.",
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a payment of more than 7 days ago, when the bills show, then the customer is told to ask the seller',
    (tester) async {
      await _open(tester, _api(refundOption: 'AskSeller'));

      expect(
        find.text('To get this payment back, ask the seller.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('customer-payment-refund-pay-1')),
        findsNothing,
      );
    },
  );
}
