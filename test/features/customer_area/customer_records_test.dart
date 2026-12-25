import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _area = '/customer-area';

Map<String, Object?> _method() => {
  'id': 'm-1',
  'kind': 'Card',
  'cardBrand': 'visa',
  'cardLast4': '4242',
  'cardExpiry': '2030-12',
  'state': 'Usable',
};

Map<String, Object?> _subscription({
  String state = 'Active',
  String? nextChargeAt = '2027-04-10T12:00:00Z',
  int? nextChargeAmount = 1800,
  Map<String, Object?>? scheduledChange,
}) => {
  'id': 's-1',
  'state': state,
  'productName': 'Pro',
  'priceId': 'p-1',
  'currency': 'BRL',
  'unitAmount': 1000,
  'interval': 'Monthly',
  'perSeat': true,
  'quantity': 2,
  'couponCode': 'SAVE10',
  'currentPeriodStart': '2027-03-10T12:00:00Z',
  'currentPeriodEnd': '2027-04-10T12:00:00Z',
  'trialEnd': null,
  'cancelAtPeriodEnd': false,
  'canceledAt': null,
  'suspendedAt': null,
  'nextChargeAt': nextChargeAt,
  'nextChargeAmount': nextChargeAmount,
  'scheduledChange': scheduledChange,
  'defaultMethod': _method(),
  'backupMethod': null,
};

Map<String, Object?> _bill({
  List<Map<String, Object?>> refunds = const [],
  String? receiptId,
}) => {
  'id': 'b-1',
  'receiptId': receiptId,
  'receiptNumber': receiptId == null ? null : 7,
  'subscriptionId': 's-1',
  'reason': 'Renewal',
  'currency': 'BRL',
  'total': 1800,
  'dueAt': '2027-03-10T12:00:00Z',
  'state': 'Paid',
  'paidAt': '2027-03-10T12:00:00Z',
  'periodStart': '2027-03-10T12:00:00Z',
  'periodEnd': '2027-04-10T12:00:00Z',
  'lines': [
    {'description': 'Pro', 'quantity': 2, 'amount': 2000},
  ],
  'payments': [
    {
      'id': 'pay-1',
      'method': 'Card',
      'amount': 1800,
      'state': 'Succeeded',
      'failureKind': null,
      'cardBrand': 'visa',
      'cardLast4': '4242',
      'createdAt': '2027-03-10T12:00:00Z',
      'settledAt': '2027-03-10T12:00:00Z',
      'refunds': refunds,
    },
  ],
};

Map<String, Object?> _details({String? taxNumber}) => {
  'name': 'Ada',
  'email': 'ada@example.com',
  'billingCountry': 'BR',
  'taxNumber': taxNumber,
};

Map<String, Object?> _receipt() => {
  'id': 'rc-1',
  'number': 7,
  'issuedAt': '2027-03-10T12:05:00Z',
  'content': {
    'seller': {'name': 'Alpha', 'country': 'BR', 'taxNumber': '11222333000181'},
    'customer': {
      'name': 'Ada',
      'email': 'ada@example.com',
      'country': 'BR',
      'taxNumber': '52998224725',
    },
    'bill': {
      'id': 'b-1',
      'reason': 'Renewal',
      'currency': 'BRL',
      'total': 1800,
      'paidAt': '2027-03-10T12:00:00Z',
      'periodStart': '2027-03-10T12:00:00Z',
      'periodEnd': '2027-04-10T12:00:00Z',
      'lines': [
        {'description': 'Pro', 'quantity': 2, 'amount': 2000},
      ],
    },
    'payment': {'method': 'Card', 'cardBrand': 'visa', 'cardLast4': '4242'},
  },
};

FakeApi _api({
  List<Map<String, Object?>>? subscriptions,
  Map<String, Object?>? bill,
}) => FakeApi()
  ..on(
    'GET /api/customer-area/subscriptions',
    FakeResponse(200, envelope(subscriptions ?? [_subscription()])),
  )
  ..on(
    'GET /api/customer-area/bills',
    FakeResponse(200, envelope([bill ?? _bill()])),
  )
  ..on(
    'GET /api/customer-area/details',
    FakeResponse(200, envelope(_details())),
  )
  ..on(
    'GET /api/customer-area/receipts/rc-1',
    FakeResponse(200, envelope(_receipt())),
  );

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  MemoryCustomerSessionStore? store,
  Locale locale = const Locale('en', 'US'),
  Size size = const Size(1280, 1600),
}) => pumpApp(
  tester,
  api,
  at: _area,
  locale: locale,
  customerStore: store ?? MemoryCustomerSessionStore(testCustomerSession()),
  size: size,
);

/// UC-39: the customer area shows the customer's subscriptions and bills, keeps their details, and signs out.
void main() {
  testWidgets(
    'given a subscription, when the area opens, then its plan, price, next charge and card are shown',
    (tester) async {
      // Step 1 (FR-CA-04)
      final api = _api();
      await _open(tester, api);

      final subscription = find.byKey(const Key('customer-subscription-s-1'));
      expect(subscription, findsOneWidget);
      expect(
        find.descendant(of: subscription, matching: find.text('Pro')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: subscription, matching: find.text('Active')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: subscription,
          matching: find.text('R\$10.00 a month · 2 seats · coupon SAVE10'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: subscription,
          matching: find.text('Next charge on 4/10/2027: R\$18.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: subscription,
          matching: find.text('Card: Visa •••• 4242, expires 12/2030'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a scheduled change, when the area opens, then it is shown with the day it starts',
    (tester) async {
      await _open(
        tester,
        _api(
          subscriptions: [
            _subscription(
              scheduledChange: {
                'priceId': 'p-2',
                'productName': 'Pro',
                'unitAmount': 10000,
                'interval': 'Yearly',
                'quantity': 3,
                'at': '2027-04-10T12:00:00Z',
              },
            ),
          ],
        ),
      );

      expect(
        find.text('From 4/10/2027: Pro, R\$100.00 a year · 3 seats'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a canceled subscription, when the area opens, then no next charge is shown',
    (tester) async {
      await _open(
        tester,
        _api(
          subscriptions: [
            _subscription(
              state: 'Canceled',
              nextChargeAt: null,
              nextChargeAmount: null,
            ),
          ],
        ),
      );

      expect(find.text('Canceled'), findsOneWidget);
      expect(find.textContaining('Next charge'), findsNothing);
    },
  );

  testWidgets(
    'given a paid bill, when the area opens, then it is shown with its payment',
    (tester) async {
      // Step 2 (FR-CA-05)
      await _open(tester, _api());

      final bill = find.byKey(const Key('customer-bill-b-1'));
      await tester.ensureVisible(bill);
      expect(
        find.descendant(of: bill, matching: find.text('R\$18.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: bill,
          matching: find.widgetWithText(BifrostStatusPill, 'Paid'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bill, matching: find.text('Due 3/10/2027')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: bill,
          matching: find.text('3/10/2027 · Visa •••• 4242 · Succeeded'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a refunded payment, when the area opens, then its refunds are shown under it',
    (tester) async {
      // UC-34 (FR-CA-05)
      await _open(
        tester,
        _api(
          bill: _bill(
            refunds: [
              {
                'id': 'r-1',
                'amount': 500,
                'kind': 'Seller',
                'state': 'Failed',
                'createdAt': '2027-03-11T12:00:00Z',
                'settledAt': '2027-03-11T12:00:00Z',
              },
              {
                'id': 'r-2',
                'amount': 800,
                'kind': 'Seller',
                'state': 'Succeeded',
                'createdAt': '2027-03-12T12:00:00Z',
                'settledAt': '2027-03-12T12:00:00Z',
              },
              {
                'id': 'r-3',
                'amount': 1000,
                'kind': 'Seller',
                'state': 'Pending',
                'createdAt': '2027-03-13T12:00:00Z',
                'settledAt': null,
              },
            ],
          ),
        ),
      );

      final bill = find.byKey(const Key('customer-bill-b-1'));
      await tester.ensureVisible(bill);
      for (final line in [
        '3/11/2027 · Refund of R\$5.00 · Failed',
        '3/12/2027 · Refund of R\$8.00 · Refunded',
        '3/13/2027 · Refund of R\$10.00 · Being confirmed',
      ]) {
        expect(
          find.descendant(of: bill, matching: find.text(line)),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets(
    'given a refunded payment, when the area opens in Portuguese, then its refund is shown in Portuguese',
    (tester) async {
      await _open(
        tester,
        _api(
          bill: _bill(
            refunds: [
              {
                'id': 'r-2',
                'amount': 800,
                'kind': 'Seller',
                'state': 'Succeeded',
                'createdAt': '2027-03-12T12:00:00Z',
                'settledAt': '2027-03-12T12:00:00Z',
              },
            ],
          ),
        ),
        locale: const Locale('pt', 'BR'),
      );

      final bill = find.byKey(const Key('customer-bill-b-1'));
      await tester.ensureVisible(bill);
      expect(
        find.descendant(
          of: bill,
          matching: find.text(
            '12/03/2027 · Reembolso de R\$\u00A08,00 · Reembolsado',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the customer changes their details, when they save, then the API keeps them and the page says so',
    (tester) async {
      // Step 3 (FR-CA-06)
      final api = _api()
        ..route(
          'PUT /api/customer-area/details',
          (request) => FakeResponse(
            200,
            envelope({
              ..._details(taxNumber: '52998224725'),
              'name': (request.body! as Map)['name'],
            }),
          ),
        );
      await _open(tester, api);

      await tester.enterText(
        find.byKey(const Key('customer-details-name')),
        'Ada Lovelace',
      );
      await tester.enterText(
        find.byKey(const Key('customer-details-tax-number')),
        '529.982.247-25',
      );
      await tester.ensureVisible(
        find.byKey(const Key('customer-details-save')),
      );
      await tester.tap(find.byKey(const Key('customer-details-save')));
      await tester.pumpAndSettle();

      expect(
        api.requests.lastWhere((request) => request.method == 'PUT').body,
        {
          'name': 'Ada Lovelace',
          'billingCountry': 'BR',
          'taxNumber': '529.982.247-25',
        },
      );
      expect(find.text('Your billing details were saved.'), findsOneWidget);
    },
  );

  testWidgets(
    'given an invalid CPF, when the details are saved, then the field says so',
    (tester) async {
      // AF-02
      final api = _api()
        ..on(
          'PUT /api/customer-area/details',
          FakeResponse(
            400,
            envelope(null, errors: ['This CPF or CNPJ is not valid.']),
          ),
        );
      await _open(tester, api);

      await tester.enterText(
        find.byKey(const Key('customer-details-tax-number')),
        '111.111.111-11',
      );
      await tester.ensureVisible(
        find.byKey(const Key('customer-details-save')),
      );
      await tester.tap(find.byKey(const Key('customer-details-save')));
      await tester.pumpAndSettle();

      expect(find.text('This CPF or CNPJ is not valid.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a signed-in customer, when they sign out, then the session ends here and in the API',
    (tester) async {
      // Step 5 (FR-CA-08)
      final api = _api()
        ..on(
          'DELETE /api/customer-area/session',
          FakeResponse(200, envelope(null)),
        );
      final store = MemoryCustomerSessionStore(testCustomerSession());
      await _open(tester, api, store: store);

      await tester.tap(find.byKey(const Key('customer-area-sign-out')));
      await tester.pumpAndSettle();

      expect(
        api.requests.where((request) => request.method == 'DELETE'),
        hasLength(1),
      );
      expect(store.session, isNull);
      expect(find.byKey(const Key('customer-area-no-session')), findsOneWidget);
    },
  );

  testWidgets(
    'given a session that ended in the API, when the area loads, then it says the session has ended',
    (tester) async {
      // AF-01
      final api = FakeApi()
        ..on(
          'GET /api/customer-area/subscriptions',
          FakeResponse(401, envelope(null)),
        )
        ..on('GET /api/customer-area/bills', FakeResponse(401, envelope(null)))
        ..on(
          'GET /api/customer-area/details',
          FakeResponse(401, envelope(null)),
        );
      final store = MemoryCustomerSessionStore(testCustomerSession());
      await _open(tester, api, store: store);

      expect(store.session, isNull);
      expect(find.byKey(const Key('customer-area-no-session')), findsOneWidget);
    },
  );

  testWidgets(
    'given a customer reading in Portuguese, when the area opens, then it is in Portuguese and they may switch',
    (tester) async {
      // Step 4 (FR-EM-04)
      await _open(tester, _api(), locale: const Locale('pt'));

      expect(find.text('Ativa'), findsOneWidget);
      expect(
        find.textContaining(
          RegExp(r'^Próxima cobrança em 10/04/2027: R\$\s18,00$'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsOneWidget);
    },
  );

  testWidgets(
    'given a paid bill with its receipt, when the customer opens it, then the receipt as of payment is shown',
    (tester) async {
      // UC-36 step 2 (FR-IV-04)
      await _open(tester, _api(bill: _bill(receiptId: 'rc-1')));

      final open = find.byKey(const Key('customer-bill-receipt-b-1'));
      await tester.ensureVisible(open);
      expect(
        find.descendant(of: open, matching: find.text('Receipt no. 7')),
        findsOneWidget,
      );
      await tester.tap(open);
      await tester.pumpAndSettle();

      final receipt = find.byKey(const Key('customer-receipt'));
      expect(receipt, findsOneWidget);
      for (final text in [
        'Receipt no. 7',
        'Paid on 3/10/2027',
        'Alpha · tax number 11222333000181',
        'Ada · tax number 52998224725',
        'Pro × 2: R\$20.00',
        'Total: R\$18.00',
        'Paid with Visa •••• 4242',
      ]) {
        expect(
          find.descendant(of: receipt, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
    },
  );

  testWidgets(
    'given a phone, when the customer opens a receipt, then it is a full-screen page with its content, and it closes',
    (tester) async {
      await _open(
        tester,
        _api(bill: _bill(receiptId: 'rc-1')),
        size: const Size(360, 760),
      );

      final open = find.byKey(const Key('customer-bill-receipt-b-1'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      final page = find.byType(Dialog);
      expect(tester.getSize(page), const Size(360, 760));
      final receipt = find.byKey(const Key('customer-receipt'));
      for (final text in [
        'Receipt no. 7',
        'Paid on 3/10/2027',
        'Total: R\$18.00',
        'Paid with Visa •••• 4242',
      ]) {
        expect(
          find.descendant(of: receipt, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(receipt, findsNothing);
    },
  );

  testWidgets(
    'given a paid bill with its receipt, when the area opens in Portuguese, then the receipt is named in Portuguese',
    (tester) async {
      await _open(
        tester,
        _api(bill: _bill(receiptId: 'rc-1')),
        locale: const Locale('pt', 'BR'),
      );

      final open = find.byKey(const Key('customer-bill-receipt-b-1'));
      await tester.ensureVisible(open);
      expect(
        find.descendant(of: open, matching: find.text('Recibo nº 7')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a bill without a receipt, when the area opens, then no receipt is offered',
    (tester) async {
      await _open(tester, _api());

      expect(find.byKey(const Key('customer-bill-receipt-b-1')), findsNothing);
    },
  );
}
