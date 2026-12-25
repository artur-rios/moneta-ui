import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/customers/domain/customers.dart';
import 'package:moneta_ui/shared/save_file.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller';
const _list = '/sellers/$_seller/customers';
const _page = '/sellers/$_seller/customers/c-1';

Map<String, Object?> _customer(String id, String name, {String? reference}) => {
  'id': id,
  'email': '${name.toLowerCase().split(' ').first}@example.com',
  'name': name,
  'billingCountry': 'BR',
  'reference': reference,
  'createdAt': '2026-12-10T10:00:00Z',
  'deletedAt': null,
};

Map<String, Object?> _payment(
  String id, {
  String state = 'Succeeded',
  int amount = 1000,
  List<Map<String, Object?>> refunds = const [],
}) => {
  'id': id,
  'method': 'Card',
  'amount': amount,
  'state': state,
  'failureKind': null,
  'cardBrand': 'visa',
  'cardLast4': '4242',
  'createdAt': '2026-12-10T10:00:00Z',
  'settledAt': '2026-12-10T10:00:01Z',
  'refunds': refunds,
};

Map<String, Object?> _detail(List<Map<String, Object?>> payments) => {
  ..._customer('c-1', 'Ada Lovelace', reference: 'user-42'),
  'taxNumber': '12345678909',
  'subscriptions': [
    {
      'id': 'sub-1',
      'productName': 'Pro',
      'state': 'Active',
      'quantity': 1,
      'currency': 'BRL',
      'cancelAtPeriodEnd': false,
    },
  ],
  'bills': [
    {
      'id': 'b-1',
      'subscriptionId': 'sub-1',
      'reason': 'SubscriptionCreate',
      'currency': 'BRL',
      'total': 1000,
      'dueAt': '2026-12-10T10:00:00Z',
      'state': 'Paid',
      'paidAt': '2026-12-10T10:00:01Z',
      'lines': <Object?>[],
      'payments': payments,
      'payable': false,
    },
  ],
};

FakeApi _fake({String role = 'Admin', List<Map<String, Object?>>? payments}) =>
    FakeApi()
      ..on(
        'GET /api/me/sellers',
        FakeResponse(
          200,
          envelope({
            'sellers': [membership(_seller, 'Alpha', role: role)],
          }),
        ),
      )
      ..on(
        'GET $_api/customers',
        FakeResponse(
          200,
          envelope([
            _customer('c-2', 'Grace Hopper'),
            _customer('c-1', 'Ada Lovelace', reference: 'user-42'),
          ]),
        ),
      )
      ..on(
        'GET $_api/customers/c-1',
        FakeResponse(200, envelope(_detail(payments ?? [_payment('p-1')]))),
      );

Session _member() => testSession(role: SessionRole.member);

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  test('given refunds, when what remains is counted, then failed ones give it back', () {
    final payment = CustomerPagePayment(
      id: 'p-1',
      state: 'Succeeded',
      amount: 1000,
      createdAt: DateTime.utc(2026, 12, 10),
      refunds: [
        CustomerPageRefund(
          amount: 300,
          state: 'Succeeded',
          createdAt: DateTime.utc(2026, 12, 11),
        ),
        CustomerPageRefund(
          amount: 500,
          state: 'Failed',
          createdAt: DateTime.utc(2026, 12, 12),
        ),
      ],
    );

    expect((payment.refundable, payment.refundPending), (700, false));
  });

  testWidgets(
    'given customers, when a member searches and opens one, then their page shows their subscription and payment',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _list, session: _member());

      expect(find.text('Grace Hopper'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('customers-search')),
        'lovelace',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/customers',
        ),
        hasLength(2),
      );

      await _tap(tester, 'customer-c-1');

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.textContaining('Reference user-42'), findsOneWidget);
      final subscription = find.byKey(const Key('customer-subscription-sub-1'));
      expect(
        find.descendant(of: subscription, matching: find.text('Pro')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: subscription,
          matching: find.widgetWithText(BifrostStatusPill, 'Active'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('•••• 4242'), findsOneWidget);
    },
  );

  testWidgets(
    'given the seller home, when a member opens the customers, then they are listed',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await _tap(tester, 'open-customers');

      expect(find.text('Ada Lovelace'), findsOneWidget);
    },
  );

  testWidgets(
    'given an Admin, when they refund part of a payment, then the amount is sent and the page read again',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/payments/p-1/refunds',
          FakeResponse(
            201,
            envelope({
              'refund': {'id': 'r-1', 'amount': 400, 'state': 'Succeeded'},
            }),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'refund-p-1');
      expect(find.textContaining('can be refunded.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('refund-amount')), '4,00');
      await _tap(tester, 'refund-confirm');

      final sent = api.requests.singleWhere(
        (r) => r.method == 'POST' && r.path == '$_api/payments/p-1/refunds',
      );
      expect(sent.body, {'amount': 400});
      expect(find.text('The payment was refunded.'), findsOneWidget);
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/customers/c-1',
        ),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given the company confirms later, when an Admin refunds the rest, then no amount is sent and it says so',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/payments/p-1/refunds',
          FakeResponse(
            202,
            envelope({
              'refund': {'id': 'r-1', 'amount': 1000, 'state': 'Pending'},
            }),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'refund-p-1');
      await _tap(tester, 'refund-confirm');

      final sent = api.requests.singleWhere(
        (r) => r.method == 'POST' && r.path == '$_api/payments/p-1/refunds',
      );
      expect(sent.body, <String, Object?>{});
      expect(
        find.text('The payment company is confirming the refund.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given an amount over what remains, when an Admin confirms, then nothing is sent (AF-01)',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'refund-p-1');
      await tester.enterText(find.byKey(const Key('refund-amount')), '10.01');
      await _tap(tester, 'refund-confirm');

      expect(
        find.text('Enter an amount above zero and no more than what remains.'),
        findsOneWidget,
      );
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );

  testWidgets(
    'given a refund being confirmed or a fully refunded payment, when an Admin opens the page, then neither offers a refund',
    (tester) async {
      await pumpApp(
        tester,
        _fake(
          payments: [
            _payment(
              'p-1',
              refunds: [
                {
                  'amount': 200,
                  'state': 'Pending',
                  'createdAt': '2026-12-11T10:00:00Z',
                },
              ],
            ),
            _payment(
              'p-2',
              refunds: [
                {
                  'amount': 1000,
                  'state': 'Succeeded',
                  'createdAt': '2026-12-11T10:00:00Z',
                },
              ],
            ),
          ],
        ),
        at: _page,
        session: _member(),
      );

      expect(find.byKey(const Key('refund-p-1')), findsNothing);
      expect(find.byKey(const Key('refund-p-2')), findsNothing);
    },
  );

  testWidgets(
    'given an Owner, when they export the customer, then the file is saved with the customer\'s data',
    (tester) async {
      final saved = <(String, String, String)>[];
      final api = _fake(role: 'Owner')
        ..on(
          'GET $_api/customers/c-1/export',
          const FakeResponse(200, {
            'exportedAt': '2026-12-15T10:00:00Z',
            'seller': 'Alpha',
            'customer': {'id': 'c-1', 'email': 'ada@example.com'},
            'subscriptions': <Object?>[],
            'bills': <Object?>[],
            'payments': <Object?>[],
            'refunds': <Object?>[],
            'receipts': <Object?>[],
            'paymentMethods': <Object?>[],
          }),
        );
      await pumpApp(
        tester,
        api,
        at: _page,
        session: _member(),
        overrides: [
          saveFileProvider.overrideWithValue(
            (name, text, type) async => saved.add((name, text, type)),
          ),
        ],
      );

      await _tap(tester, 'customer-export');

      final (name, text, type) = saved.single;
      expect((name, type), ('customer-c-1.json', 'application/json'));
      expect(text, contains('"email": "ada@example.com"'));
      expect(find.text("The customer's data was downloaded."), findsOneWidget);
    },
  );

  testWidgets(
    'given a Viewer, when they open a customer, then they can neither refund nor export (AF-04)',
    (tester) async {
      await pumpApp(
        tester,
        _fake(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.byKey(const Key('refund-p-1')), findsNothing);
      expect(find.byKey(const Key('customer-export')), findsNothing);
    },
  );

  testWidgets(
    'given an Admin, when they confirm deleting the customer\'s personal data, then it is asked and the page read again',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/customers/c-1/erase',
          FakeResponse(
            200,
            envelope({
              ..._customer('c-1', 'Ada'),
              'deletedAt': '2026-12-15T10:00:00Z',
            }),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'customer-erase');
      expect(
        find.text("Delete this customer's personal data?"),
        findsOneWidget,
      );
      await _tap(tester, 'customer-erase-confirm');

      expect(
        api.requests.where(
          (r) => r.method == 'POST' && r.path == '$_api/customers/c-1/erase',
        ),
        hasLength(1),
      );
      expect(
        find.text("The customer's personal data was deleted."),
        findsOneWidget,
      );
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/customers/c-1',
        ),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given an Admin who cancels the confirmation, when they close it, then nothing is asked',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'customer-erase');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );

  testWidgets(
    'given a payment being confirmed, when an Admin deletes the customer\'s data, then the API\'s reason shows',
    (tester) async {
      const reason =
          'A payment of this customer is still being confirmed. Try again once it settles.';
      final api = _fake()
        ..on(
          'POST $_api/customers/c-1/erase',
          FakeResponse(409, envelope(null, errors: [reason])),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'customer-erase');
      await _tap(tester, 'customer-erase-confirm');

      expect(find.text(reason), findsOneWidget);
    },
  );

  testWidgets(
    'given an erased customer, when an Admin opens them, then the page says so and offers no deletion',
    (tester) async {
      final api = FakeApi()
        ..on(
          'GET /api/me/sellers',
          FakeResponse(
            200,
            envelope({
              'sellers': [membership(_seller, 'Alpha', role: 'Admin')],
            }),
          ),
        )
        ..on(
          'GET $_api/customers/c-1',
          FakeResponse(
            200,
            envelope({
              ..._detail(const []),
              'email': null,
              'name': null,
              'reference': null,
              'taxNumber': null,
              'deletedAt': '2026-12-15T10:00:00Z',
            }),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('Erased customer'), findsOneWidget);
      expect(find.byKey(const Key('customer-erased')), findsOneWidget);
      expect(find.byKey(const Key('customer-erase')), findsNothing);
    },
  );
}
