import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/payment-accounts';
const _accounts = '/api/sellers/$_seller/payment-accounts';

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _account(
  String id,
  String company,
  List<String> currencies,
) => {
  'id': id,
  'company': company,
  'state': 'Active',
  'methods': ['Card'],
  'currencies': currencies,
  'credentials': [
    {'name': 'api_key', 'label': 'Secret key', 'secret': true, 'shown': '4242'},
  ],
  'notificationAddress': 'https://moneta-api.test/webhooks/$company/$id',
  'connectedAt': '2026-12-13T12:00:00Z',
};

FakeApi _api({String role = 'Owner'}) => FakeApi()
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
    'GET /api/payment-companies',
    FakeResponse(
      200,
      envelope({
        'companies': [
          {
            'company': 'stripe',
            'fields': [
              {'name': 'api_key', 'label': 'Secret key', 'secret': true},
            ],
          },
          {
            'company': 'pagarme',
            'fields': [
              {'name': 'api_key', 'label': 'Secret key', 'secret': true},
            ],
          },
        ],
      }),
    ),
  )
  ..on(
    'GET $_accounts',
    FakeResponse(
      200,
      envelope({
        'accounts': [
          _account('a-1', 'stripe', ['BRL', 'USD']),
          _account('a-2', 'pagarme', ['BRL']),
        ],
      }),
    ),
  )
  ..on(
    'GET /api/sellers/$_seller/payment-orders',
    FakeResponse(
      200,
      envelope({
        'orders': [
          {
            'method': 'Card',
            'currency': 'BRL',
            'accounts': [
              {'id': 'a-1', 'company': 'stripe'},
              {'id': 'a-2', 'company': 'pagarme'},
            ],
          },
          {
            'method': 'Card',
            'currency': 'USD',
            'accounts': [
              {'id': 'a-1', 'company': 'stripe'},
            ],
          },
        ],
      }),
    ),
  );

void main() {
  testWidgets(
    'given an Owner, when they replace Stripe\'s credentials, then the new ones are sent and the accounts page shows again',
    (tester) async {
      final api = _api()
        ..on(
          'PUT $_accounts/a-1/credentials',
          FakeResponse(
            200,
            envelope(_account('a-1', 'stripe', ['BRL', 'USD'])),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('replace-stripe')));
      await tester.pumpAndSettle();
      expect(find.text('Replace Stripe credentials'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('credential-api_key')),
        'sk_test_9999',
      );
      await tester.tap(find.byKey(const Key('connect-submit')));
      await tester.pumpAndSettle();

      final put = api.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.body, {
        'credentials': {'api_key': 'sk_test_9999'},
      });
      expect(find.text('Payment accounts'), findsOneWidget);
    },
  );

  testWidgets(
    'given the company rejects the new credentials, when an Owner replaces them, then the form says so and stays open',
    (tester) async {
      final api = _api()
        ..on(
          'PUT $_accounts/a-1/credentials',
          FakeResponse(
            422,
            envelope(null, errors: ['The company rejected these credentials.']),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '$_page/a-1/credentials',
        session: _member(),
      );

      await tester.enterText(
        find.byKey(const Key('credential-api_key')),
        'sk_test_9999',
      );
      await tester.tap(find.byKey(const Key('connect-submit')));
      await tester.pumpAndSettle();

      expect(
        find.text('The company rejected these credentials.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('connect-submit')), findsOneWidget);
    },
  );

  testWidgets(
    'given Stripe is the only account for cards in USD, when an Owner removes it, then they are warned and it is removed',
    (tester) async {
      final api = _api()
        ..on(
          'DELETE $_accounts/a-1',
          FakeResponse(
            200,
            envelope(_account('a-1', 'stripe', ['BRL', 'USD'])),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('remove-stripe')));
      await tester.pumpAndSettle();
      expect(find.text('Remove Stripe?'), findsOneWidget);
      expect(
        find.text('Checkouts will stop offering Card in USD.'),
        findsOneWidget,
      );
      expect(
        find.text('Checkouts will stop offering Card in BRL.'),
        findsNothing,
      );
      await tester.tap(find.byKey(const Key('remove-confirm')));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'DELETE'), hasLength(1));
      expect(find.text('Payment account removed.'), findsOneWidget);
      expect(
        api.requests.where((r) => r.method == 'GET' && r.path == _accounts),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given the removal dialog, when the Owner cancels, then nothing is removed',
    (tester) async {
      final api = _api();
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('remove-pagarme')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Checkouts will stop offering'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'DELETE'), isEmpty);
    },
  );

  testWidgets(
    'given a Viewer, when they open the payment accounts, then nothing can be replaced or removed',
    (tester) async {
      await pumpApp(
        tester,
        _api(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.byKey(const Key('replace-stripe')), findsNothing);
      expect(find.byKey(const Key('remove-stripe')), findsNothing);
    },
  );
}
