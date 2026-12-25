import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller';
const _page = '/sellers/$_seller/customers/c-1';
const _subscriptions = '$_api/subscriptions';

const _settling =
    'A payment of this subscription is being confirmed. Try again in a few minutes.';
const _roleForbids = 'Your role in this seller does not allow this.';
const _notFound = 'This subscription does not exist.';

Map<String, Object?> _subscription({
  String state = 'Active',
  bool cancelAtPeriodEnd = false,
}) => {
  'id': 'sub-1',
  'productName': 'Pro',
  'state': state,
  'quantity': 1,
  'currency': 'BRL',
  'currentPeriodStart': '2027-03-10T12:00:00Z',
  'currentPeriodEnd': '2027-04-10T12:00:00Z',
  'cancelAtPeriodEnd': cancelAtPeriodEnd,
};

Map<String, Object?> _answer({
  String state = 'Active',
  bool cancelAtPeriodEnd = false,
}) => {
  'subscription': {
    'id': 'sub-1',
    'customerId': 'c-1',
    'priceId': 'p-1',
    'quantity': 1,
    'couponCode': null,
    'currency': 'BRL',
    'state': state,
    'givesAccess': state != 'Canceled',
    'currentPeriodStart': '2027-03-10T12:00:00Z',
    'currentPeriodEnd': '2027-04-10T12:00:00Z',
    'trialEnd': null,
    'cancelAtPeriodEnd': cancelAtPeriodEnd,
    'canceledAt': null,
    'suspendedAt': null,
    'scheduledPriceId': null,
    'scheduledQuantity': null,
    'metadata': <String, String>{},
  },
  'bill': null,
};

FakeApi _fake({
  String role = 'Admin',
  String sellerState = 'Active',
  String state = 'Active',
  bool cancelAtPeriodEnd = false,
}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [
          membership(_seller, 'Alpha', role: role, state: sellerState),
        ],
      }),
    ),
  )
  ..on(
    'GET $_api/customers/c-1',
    FakeResponse(
      200,
      envelope({
        'id': 'c-1',
        'email': 'ada@example.com',
        'name': 'Ada Lovelace',
        'billingCountry': 'BR',
        'reference': null,
        'createdAt': '2026-12-10T10:00:00Z',
        'deletedAt': null,
        'taxNumber': null,
        'subscriptions': [
          _subscription(state: state, cancelAtPeriodEnd: cancelAtPeriodEnd),
        ],
        'bills': <Object?>[],
      }),
    ),
  );

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  Locale locale = const Locale('en', 'US'),
  Size size = const Size(1280, 1600),
}) => pumpApp(
  tester,
  api,
  at: _page,
  session: testSession(role: SessionRole.member),
  locale: locale,
  size: size,
);

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Iterable<FakeRequest> _posts(FakeApi api) =>
    api.requests.where((r) => r.method == 'POST');

int _reads(FakeApi api) => api.requests
    .where((r) => r.method == 'GET' && r.path == '$_api/customers/c-1')
    .length;

/// The subscription's card names its product and shows its state as a status pill.
void _expectState(String product, String state) {
  final card = find.byKey(const Key('customer-subscription-sub-1'));
  expect(
    find.descendant(of: card, matching: find.text(product)),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: card,
      matching: find.widgetWithText(BifrostStatusPill, state),
    ),
    findsOneWidget,
  );
}

/// UC-29 from the seller area: an Owner or Admin cancels a customer's subscription on UC-40's customer page, or undoes
/// the cancellation.
void main() {
  testWidgets(
    'given a phone, when an Owner cancels a subscription now, then the choice is a full-screen form with the same choices and Immediately is sent',
    (tester) async {
      final api = _fake(role: 'Owner')
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(200, envelope(_answer(state: 'Canceled'))),
        );
      await _open(tester, api, size: const Size(360, 760));

      await _tap(tester, 'subscription-cancel-sub-1');
      expect(find.byType(AlertDialog), findsNothing);
      final form = find.byType(Dialog);
      expect(tester.getSize(form), const Size(360, 760));
      for (final key in [
        'seller-cancel-at-period-end',
        'seller-cancel-now',
        'seller-cancel-keep',
        'seller-cancel-confirm',
      ]) {
        expect(
          find.descendant(of: form, matching: find.byKey(Key(key))),
          findsOneWidget,
          reason: key,
        );
      }
      await _tap(tester, 'seller-cancel-now');
      await _tap(tester, 'seller-cancel-confirm');

      expect(form, findsNothing);
      expect(_posts(api).single.body, {'timing': 'Immediately'});
    },
  );

  testWidgets(
    'given an active subscription, when a member opens the customer, then its state, period end and id show',
    (tester) async {
      await _open(tester, _fake());

      _expectState('Pro', 'Active');
      expect(find.text('Current period ends on 4/10/2027'), findsOneWidget);
      expect(find.text('Cancels on 4/10/2027'), findsNothing);
      expect(find.text('ID sub-1'), findsOneWidget);
    },
  );

  testWidgets(
    'given an Admin, when they cancel at the end of the period, then it is the default, the date is said and the page read again',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(200, envelope(_answer(cancelAtPeriodEnd: true))),
        );
      await _open(tester, api);

      await _tap(tester, 'subscription-cancel-sub-1');
      expect(find.text('Cancel subscription?'), findsOneWidget);
      expect(find.text('At the end of the period (4/10/2027)'), findsOneWidget);
      await _tap(tester, 'seller-cancel-confirm');

      expect(_posts(api).single.path, '$_subscriptions/sub-1/cancel');
      expect(_posts(api).single.body, {'timing': 'AtPeriodEnd'});
      expect(
        find.text('The subscription stays active until 4/10/2027, then ends.'),
        findsOneWidget,
      );
      expect(_reads(api), 2);
    },
  );

  testWidgets(
    'given an Owner, when they choose to cancel now, then the dialog warns of the loss of access and Immediately is sent',
    (tester) async {
      final api = _fake(role: 'Owner')
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(200, envelope(_answer(state: 'Canceled'))),
        );
      await _open(tester, api);

      await _tap(tester, 'subscription-cancel-sub-1');
      await _tap(tester, 'seller-cancel-now');
      expect(
        find.text(
          "The customer loses access at once, and the subscription's open bills are voided.",
        ),
        findsOneWidget,
      );
      await _tap(tester, 'seller-cancel-confirm');

      expect(_posts(api).single.body, {'timing': 'Immediately'});
      expect(find.text('The subscription is canceled.'), findsOneWidget);
      expect(_reads(api), 2);
    },
  );

  testWidgets(
    'given the dialog, when the Admin keeps the subscription, then nothing is asked',
    (tester) async {
      final api = _fake();
      await _open(tester, api);

      await _tap(tester, 'subscription-cancel-sub-1');
      await _tap(tester, 'seller-cancel-keep');

      expect(_posts(api), isEmpty);
      expect(find.byKey(const Key('seller-cancel-confirm')), findsNothing);
    },
  );

  testWidgets(
    'given a cancellation at the period end, when an Admin undoes it, then the API is asked and it renews again',
    (tester) async {
      final api = _fake(cancelAtPeriodEnd: true)
        ..on(
          'POST $_subscriptions/sub-1/uncancel',
          FakeResponse(200, envelope(_answer())),
        );
      await _open(tester, api);

      expect(find.text('Cancels on 4/10/2027'), findsOneWidget);
      expect(find.text('Current period ends on 4/10/2027'), findsNothing);
      await _tap(tester, 'subscription-uncancel-sub-1');

      expect(_posts(api).single.path, '$_subscriptions/sub-1/uncancel');
      expect(
        find.text(
          'The cancellation is undone: the subscription renews as before.',
        ),
        findsOneWidget,
      );
      expect(_reads(api), 2);
    },
  );

  testWidgets(
    'given a cancellation at the period end, when an Admin cancels again, then only now is offered',
    (tester) async {
      final api = _fake(cancelAtPeriodEnd: true)
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(200, envelope(_answer(state: 'Canceled'))),
        );
      await _open(tester, api);

      await _tap(tester, 'subscription-cancel-sub-1');
      expect(
        find.byKey(const Key('seller-cancel-at-period-end')),
        findsNothing,
      );
      await _tap(tester, 'seller-cancel-confirm');

      expect(_posts(api).single.body, {'timing': 'Immediately'});
    },
  );

  testWidgets(
    'given a suspended subscription, when an Admin opens the dialog, then only canceling now is offered (AF-03)',
    (tester) async {
      await _open(tester, _fake(state: 'Suspended'));

      await _tap(tester, 'subscription-cancel-sub-1');

      expect(
        find.text('This subscription is suspended, so canceling ends it now.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('seller-cancel-at-period-end')),
        findsNothing,
      );
      expect(find.byKey(const Key('seller-cancel-now')), findsOneWidget);
    },
  );

  testWidgets(
    'given a canceled subscription, when an Admin opens the customer, then it can be neither canceled nor undone',
    (tester) async {
      await _open(tester, _fake(state: 'Canceled'));

      _expectState('Pro', 'Canceled');
      expect(find.textContaining('4/10/2027'), findsNothing);
      expect(find.byKey(const Key('subscription-cancel-sub-1')), findsNothing);
      expect(
        find.byKey(const Key('subscription-uncancel-sub-1')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given a Viewer, when they open the customer, then they see the subscription but can neither cancel nor undo (AF-05)',
    (tester) async {
      await _open(tester, _fake(role: 'Viewer', cancelAtPeriodEnd: true));

      expect(find.text('Cancels on 4/10/2027'), findsOneWidget);
      expect(find.text('ID sub-1'), findsOneWidget);
      expect(find.byKey(const Key('subscription-cancel-sub-1')), findsNothing);
      expect(
        find.byKey(const Key('subscription-uncancel-sub-1')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given a suspended seller, when an Owner opens the customer, then nothing can be canceled',
    (tester) async {
      await _open(tester, _fake(role: 'Owner', sellerState: 'Suspended'));

      _expectState('Pro', 'Active');
      expect(find.byKey(const Key('subscription-cancel-sub-1')), findsNothing);
    },
  );

  testWidgets(
    'given a payment being confirmed, when an Admin cancels now, then they are asked to try again later',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(409, envelope(null, errors: [_settling])),
        );
      await _open(tester, api);

      await _tap(tester, 'subscription-cancel-sub-1');
      await _tap(tester, 'seller-cancel-now');
      await _tap(tester, 'seller-cancel-confirm');

      expect(
        find.text(
          'A payment is being confirmed. Try again in a few minutes; nothing changed.',
        ),
        findsOneWidget,
      );
      expect(_reads(api), 2);
    },
  );

  for (final (status, message) in [(403, _roleForbids), (404, _notFound)]) {
    testWidgets(
      'given the API answers $status, when an Admin cancels, then its message shows',
      (tester) async {
        final api = _fake()
          ..on(
            'POST $_subscriptions/sub-1/cancel',
            FakeResponse(status, envelope(null, errors: [message])),
          );
        await _open(tester, api);

        await _tap(tester, 'subscription-cancel-sub-1');
        await _tap(tester, 'seller-cancel-confirm');

        expect(find.text(message), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given nothing left to undo, when an Admin undoes the cancellation, then it says so (AF-02)',
    (tester) async {
      final api = _fake(cancelAtPeriodEnd: true)
        ..on(
          'POST $_subscriptions/sub-1/uncancel',
          FakeResponse(
            409,
            envelope(
              null,
              errors: [
                'This subscription has no cancellation to undo, or its period has already ended.',
              ],
            ),
          ),
        );
      await _open(tester, api);

      await _tap(tester, 'subscription-uncancel-sub-1');

      expect(
        find.text('There is no cancellation to undo, or the period has ended.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a subscription, when a member copies its id, then it is on the clipboard and the page says so',
    (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add(
              (call.arguments as Map<Object?, Object?>)['text']! as String,
            );
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _open(tester, _fake(role: 'Viewer'));

      await _tap(tester, 'subscription-copy-id-sub-1');

      expect(copied, ['sub-1']);
      expect(find.text('Subscription ID copied.'), findsOneWidget);
    },
  );

  testWidgets(
    'given Portuguese, when an Admin cancels at the end of the period, then it is said in Portuguese',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(200, envelope(_answer(cancelAtPeriodEnd: true))),
        );
      await _open(tester, api, locale: const Locale('pt', 'BR'));

      expect(
        find.text('O período atual termina em 10/04/2027'),
        findsOneWidget,
      );
      await _tap(tester, 'subscription-cancel-sub-1');
      expect(find.text('No fim do período (10/04/2027)'), findsOneWidget);
      await _tap(tester, 'seller-cancel-confirm');

      expect(
        find.text(
          'A assinatura continua ativa até 10/04/2027 e então termina.',
        ),
        findsOneWidget,
      );
    },
  );
}
