import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/payment-accounts';
const _accounts = '/api/sellers/$_seller/payment-accounts';

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _stripe() => {
  'company': 'stripe',
  'fields': [
    {'name': 'api_key', 'label': 'Secret key', 'secret': true},
    {'name': 'publishable_key', 'label': 'Publishable key', 'secret': false},
    {
      'name': 'webhook_secret',
      'label': 'Webhook signing secret',
      'secret': true,
    },
    {'name': 'currencies', 'label': 'Currencies', 'secret': false},
  ],
};

Map<String, Object?> _account() => {
  'id': 'a-1',
  'company': 'stripe',
  'state': 'Active',
  'methods': ['Card'],
  'currencies': ['BRL', 'USD'],
  'credentials': [
    {'name': 'api_key', 'label': 'Secret key', 'secret': true, 'shown': '4242'},
    {
      'name': 'publishable_key',
      'label': 'Publishable key',
      'secret': false,
      'shown': 'pk_test_abc',
    },
  ],
  'notificationAddress': 'https://moneta-api.test/webhooks/stripe/a-1',
  'connectedAt': '2026-12-13T12:00:00Z',
};

FakeApi _api({
  String role = 'Owner',
  String state = 'Active',
  List<Map<String, Object?>> accounts = const [],
}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: role, state: state)],
      }),
    ),
  )
  ..on(
    'GET /api/payment-companies',
    FakeResponse(
      200,
      envelope({
        'companies': [_stripe()],
      }),
    ),
  )
  ..on('GET $_accounts', FakeResponse(200, envelope({'accounts': accounts})));

Future<void> _fill(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('credential-api_key')),
    'sk_test_4242',
  );
  await tester.enterText(
    find.byKey(const Key('credential-publishable_key')),
    'pk_test_abc',
  );
  await tester.enterText(
    find.byKey(const Key('credential-webhook_secret')),
    'whsec_abc',
  );
  await tester.enterText(
    find.byKey(const Key('credential-currencies')),
    'BRL,USD',
  );
}

Future<void> _connect(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('connect-submit')));
  await tester.tap(find.byKey(const Key('connect-submit')));
  await tester.pumpAndSettle();
}

Future<void> _openStripe(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('connect-stripe')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given an Owner without accounts, when they connect Stripe, then the credentials are sent and the account is shown with its address',
    (tester) async {
      var connected = false;
      final api = _api()
        ..route(
          'GET $_accounts',
          (_) => FakeResponse(
            200,
            envelope({
              'accounts': connected ? [_account()] : <Map<String, Object?>>[],
            }),
          ),
        )
        ..route('POST $_accounts', (_) {
          connected = true;
          return FakeResponse(201, envelope(_account()));
        });
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('No payment account is connected yet.'), findsOneWidget);
      await _openStripe(tester);
      expect(find.text('Secret key'), findsOneWidget);
      expect(find.text('Webhook signing secret'), findsOneWidget);
      await _fill(tester);
      await _connect(tester);

      final post = api.requests.singleWhere((r) => r.method == 'POST');
      expect(post.body, {
        'company': 'stripe',
        'credentials': {
          'api_key': 'sk_test_4242',
          'publishable_key': 'pk_test_abc',
          'webhook_secret': 'whsec_abc',
          'currencies': 'BRL,USD',
        },
      });
      expect(find.text('Stripe'), findsOneWidget);
      expect(
        find.text('https://moneta-api.test/webhooks/stripe/a-1'),
        findsOneWidget,
      );
      expect(find.text('•••• 4242'), findsOneWidget);
      expect(find.text('pk_test_abc'), findsOneWidget);
      expect(find.text('Card · BRL, USD'), findsOneWidget);
      expect(find.byKey(const Key('connect-stripe')), findsNothing);
    },
  );

  testWidgets(
    'given a Viewer, when they open the payment accounts, then they see them but cannot connect one',
    (tester) async {
      await pumpApp(
        tester,
        _api(role: 'Viewer', accounts: [_account()]),
        at: _page,
        session: _member(),
      );

      expect(find.text('Stripe'), findsOneWidget);
      expect(
        find.text('Only Owners can connect and change payment accounts.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('connect-stripe')), findsNothing);
    },
  );

  testWidgets(
    'given a suspended seller, when its Owner opens the payment accounts, then nothing can be connected',
    (tester) async {
      await pumpApp(
        tester,
        _api(state: 'Suspended'),
        at: _page,
        session: _member(),
      );

      expect(find.byKey(const Key('connect-stripe')), findsNothing);
    },
  );

  for (final (status, error, shown) in [
    (
      409,
      'This seller already has an account at this company. Replace its credentials instead.',
      'This seller already has an account at this company. Replace its credentials instead.',
    ),
    (
      422,
      'The company rejected these credentials.',
      'The company rejected these credentials.',
    ),
    (
      422,
      'These are live credentials. Outside production, connect the company\'s sandbox or test account.',
      'These are live credentials. Outside production, connect the company\'s sandbox or test account.',
    ),
    (
      503,
      'The company could not be reached. Try again later.',
      'The company could not be reached. Try again later.',
    ),
    (
      400,
      'The credential api_key is invalid: expected a secret key starting with sk_test_ or sk_live_.',
      'The credential api_key is invalid: expected a secret key starting with sk_test_ or sk_live_.',
    ),
  ]) {
    testWidgets(
      'given the API answers $status "$error", when an Owner connects, then the form says so and stays open',
      (tester) async {
        final api = _api()
          ..on(
            'POST $_accounts',
            FakeResponse(status, envelope(null, errors: [error])),
          );
        await pumpApp(tester, api, at: _page, session: _member());
        await _openStripe(tester);
        await _fill(tester);
        await _connect(tester);

        expect(find.text(shown), findsOneWidget);
        expect(find.byKey(const Key('connect-submit')), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given an empty credential, when an Owner connects, then the field is required before anything is sent',
    (tester) async {
      final api = _api();
      await pumpApp(tester, api, at: _page, session: _member());
      await _openStripe(tester);
      await _fill(tester);
      await tester.enterText(
        find.byKey(const Key('credential-webhook_secret')),
        ' ',
      );
      await _connect(tester);

      expect(find.text('Required'), findsOneWidget);
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );
}
