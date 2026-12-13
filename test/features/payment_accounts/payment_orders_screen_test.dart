import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/payment-orders';
const _orders = '/api/sellers/$_seller/payment-orders';

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _order(String currency, List<(String, String)> accounts) =>
    {
      'method': 'Card',
      'currency': currency,
      'accounts': [
        for (final (id, company) in accounts) {'id': id, 'company': company},
      ],
    };

Map<String, Object?> _two() => {
  'orders': [
    _order('BRL', [('a-1', 'stripe'), ('a-2', 'pagarme')]),
    _order('USD', [('a-1', 'stripe')]),
  ],
};

FakeApi _api({String role = 'Owner', Map<String, Object?>? orders}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: role)],
      }),
    ),
  )
  ..on('GET $_orders', FakeResponse(200, envelope(orders ?? _two())));

void main() {
  testWidgets(
    'given an Owner with two accounts in BRL, when they move Stripe down and save, then every order is sent in the new order',
    (tester) async {
      final api = _api()
        ..route('PUT $_orders', (_) => FakeResponse(200, envelope(_two())));
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('Card · BRL'), findsOneWidget);
      await tester.tap(find.byKey(const Key('order-Card-BRL-down-a-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('orders-save')));
      await tester.pumpAndSettle();

      final put = api.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.body, {
        'orders': [
          {
            'method': 'Card',
            'currency': 'BRL',
            'accounts': ['a-2', 'a-1'],
          },
          {
            'method': 'Card',
            'currency': 'USD',
            'accounts': ['a-1'],
          },
        ],
      });
      expect(find.text('Payment orders saved.'), findsOneWidget);
    },
  );

  testWidgets(
    'given an order with a single account and one with none, when an Owner opens the orders, then neither can be moved',
    (tester) async {
      await pumpApp(
        tester,
        _api(
          orders: {
            'orders': [
              _order('BRL', [('a-1', 'stripe')]),
              _order('USD', []),
            ],
          },
        ),
        at: _page,
        session: _member(),
      );

      expect(find.text('Only one account serves this order.'), findsOneWidget);
      expect(find.text('No account serves this order yet.'), findsOneWidget);
      expect(find.byKey(const Key('order-Card-BRL-down-a-1')), findsNothing);
      expect(find.byKey(const Key('order-Card-BRL-up-a-1')), findsNothing);
    },
  );

  testWidgets(
    'given a Viewer, when they open the orders, then they see them but cannot change them',
    (tester) async {
      await pumpApp(
        tester,
        _api(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.text('Stripe'), findsNWidgets(2));
      expect(
        find.text('Only Owners can connect and change payment accounts.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('order-Card-BRL-down-a-1')), findsNothing);
      expect(find.byKey(const Key('orders-save')), findsNothing);
    },
  );

  testWidgets(
    'given the API refuses the orders, when an Owner saves, then the page says why and reads them again',
    (tester) async {
      const refusal =
          'The payment accounts changed meanwhile. Read the orders again.';
      final api = _api()
        ..on(
          'PUT $_orders',
          FakeResponse(400, envelope(null, errors: [refusal])),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('order-Card-BRL-up-a-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('orders-save')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'The payment accounts changed meanwhile. Here they are again.',
        ),
        findsOneWidget,
      );
      expect(
        api.requests.where((r) => r.method == 'GET' && r.path == _orders),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given the payment accounts page with an account, when a member opens the orders, then the orders page shows',
    (tester) async {
      final api = _api()
        ..on(
          'GET /api/payment-companies',
          FakeResponse(200, envelope({'companies': <Object?>[]})),
        )
        ..on(
          'GET /api/sellers/$_seller/payment-accounts',
          FakeResponse(
            200,
            envelope({
              'accounts': [
                {
                  'id': 'a-1',
                  'company': 'stripe',
                  'state': 'Active',
                  'methods': ['Card'],
                  'currencies': ['BRL'],
                  'credentials': <Object?>[],
                  'notificationAddress':
                      'https://moneta-api.test/webhooks/stripe/a-1',
                  'connectedAt': '2026-12-13T12:00:00Z',
                },
              ],
            }),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '/sellers/$_seller/payment-accounts',
        session: _member(),
      );

      await tester.tap(find.byKey(const Key('open-payment-orders')));
      await tester.pumpAndSettle();

      expect(find.text('Payment orders'), findsOneWidget);
      expect(find.text('Card · BRL'), findsOneWidget);
    },
  );
}
