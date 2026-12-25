import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _settling =
    'A payment of this subscription is being confirmed. Try again in a few minutes.';

Map<String, Object?> _subscription({
  String state = 'Active',
  bool cancelAtPeriodEnd = false,
}) => {
  'id': 's-1',
  'state': state,
  'productName': 'Pro',
  'priceId': 'p-1',
  'currency': 'BRL',
  'unitAmount': 1000,
  'interval': 'Monthly',
  'perSeat': false,
  'quantity': 1,
  'couponCode': null,
  'currentPeriodStart': '2027-03-10T12:00:00Z',
  'currentPeriodEnd': '2027-04-10T12:00:00Z',
  'trialEnd': null,
  'cancelAtPeriodEnd': cancelAtPeriodEnd,
  'canceledAt': null,
  'suspendedAt': null,
  'nextChargeAt': cancelAtPeriodEnd ? null : '2027-04-10T12:00:00Z',
  'nextChargeAmount': cancelAtPeriodEnd ? null : 1000,
  'scheduledChange': null,
  'defaultMethod': null,
  'backupMethod': null,
};

Map<String, Object?> _answer({
  String state = 'Active',
  bool cancelAtPeriodEnd = false,
}) => {
  'subscription': {
    'id': 's-1',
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

FakeApi _api({String state = 'Active', bool cancelAtPeriodEnd = false}) =>
    FakeApi()
      ..on(
        'GET /api/customer-area/subscriptions',
        FakeResponse(
          200,
          envelope([
            _subscription(state: state, cancelAtPeriodEnd: cancelAtPeriodEnd),
          ]),
        ),
      )
      ..on('GET /api/customer-area/bills', FakeResponse(200, envelope([])))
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

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  Locale locale = const Locale('en', 'US'),
  Size size = const Size(1280, 1600),
}) => pumpApp(
  tester,
  api,
  at: '/customer-area',
  locale: locale,
  customerStore: MemoryCustomerSessionStore(testCustomerSession()),
  size: size,
);

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// UC-29: the customer cancels a subscription from the customer area, or undoes the cancellation.
void main() {
  group('on a phone', () {
    for (final (key, timing) in [
      ('customer-cancel-keep', null),
      ('customer-cancel-at-period-end', 'AtPeriodEnd'),
      ('customer-cancel-now', 'Immediately'),
    ]) {
      testWidgets(
        'given an active subscription, when the customer answers $key, then the three answers are a bottom sheet and that one is taken',
        (tester) async {
          final api = _api()
            ..on(
              'POST /api/customer-area/subscriptions/s-1/cancel',
              FakeResponse(200, envelope(_answer(cancelAtPeriodEnd: true))),
            );
          await _open(tester, api, size: const Size(360, 760));

          await _tap(tester, 'customer-subscription-cancel-s-1');
          expect(find.byType(AlertDialog), findsNothing);
          final sheet = find.byType(BottomSheet);
          expect(sheet, findsOneWidget);
          for (final answer in [
            'customer-cancel-keep',
            'customer-cancel-at-period-end',
            'customer-cancel-now',
          ]) {
            expect(
              find.descendant(of: sheet, matching: find.byKey(Key(answer))),
              findsOneWidget,
              reason: answer,
            );
          }
          await _tap(tester, key);

          expect(sheet, findsNothing);
          final posts = api.requests.where((r) => r.method == 'POST');
          if (timing == null) {
            expect(posts, isEmpty);
          } else {
            expect(posts.single.body, {'timing': timing});
          }
        },
      );
    }
  });

  testWidgets(
    'given an active subscription, when the customer cancels at the end of the period, then the API is asked and the date is said',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/cancel',
          FakeResponse(200, envelope(_answer(cancelAtPeriodEnd: true))),
        );
      await _open(tester, api);

      await _tap(tester, 'customer-subscription-cancel-s-1');
      await _tap(tester, 'customer-cancel-at-period-end');

      final cancel = api.requests.singleWhere((r) => r.method == 'POST');
      expect(cancel.body, {'timing': 'AtPeriodEnd'});
      expect(find.byKey(const Key('customer-cancel-now')), findsNothing);
      expect(
        find.text('Your subscription stays active until 4/10/2027, then ends.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given an active subscription, when the customer cancels now, then it is canceled at once',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/cancel',
          FakeResponse(200, envelope(_answer(state: 'Canceled'))),
        );
      await _open(tester, api);

      await _tap(tester, 'customer-subscription-cancel-s-1');
      await _tap(tester, 'customer-cancel-now');

      final cancel = api.requests.singleWhere((r) => r.method == 'POST');
      expect(cancel.body, {'timing': 'Immediately'});
      expect(find.text('Your subscription is canceled.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the dialog, when the customer keeps the subscription, then nothing is asked',
    (tester) async {
      final api = _api();
      await _open(tester, api);

      await _tap(tester, 'customer-subscription-cancel-s-1');
      await _tap(tester, 'customer-cancel-keep');

      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
      expect(find.byKey(const Key('customer-cancel-now')), findsNothing);
    },
  );

  testWidgets(
    'given a cancellation at the end of the period, when the area opens and the customer undoes it, then it renews again',
    (tester) async {
      final api = _api(cancelAtPeriodEnd: true)
        ..on(
          'POST /api/customer-area/subscriptions/s-1/uncancel',
          FakeResponse(200, envelope(_answer())),
        );
      await _open(tester, api);

      expect(find.text('Ends on 4/10/2027'), findsOneWidget);
      expect(
        find.byKey(const Key('customer-subscription-cancel-s-1')),
        findsNothing,
      );
      await _tap(tester, 'customer-subscription-uncancel-s-1');

      expect(
        api.requests.where(
          (r) =>
              r.method == 'POST' &&
              r.path == '/api/customer-area/subscriptions/s-1/uncancel',
        ),
        hasLength(1),
      );
      expect(
        find.text('The cancellation is undone: your subscription renews.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a suspended subscription, when the customer opens the dialog, then only canceling now is offered',
    (tester) async {
      await _open(tester, _api(state: 'Suspended'));

      await _tap(tester, 'customer-subscription-cancel-s-1');

      expect(find.byKey(const Key('customer-cancel-now')), findsOneWidget);
      expect(
        find.byKey(const Key('customer-cancel-at-period-end')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given a payment being confirmed, when the customer cancels now, then they are asked to try again later',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/cancel',
          FakeResponse(409, envelope(null, errors: [_settling])),
        );
      await _open(tester, api);

      await _tap(tester, 'customer-subscription-cancel-s-1');
      await _tap(tester, 'customer-cancel-now');

      expect(
        find.text(
          'A payment is being confirmed. Try again in a few minutes; nothing changed.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a canceled subscription, when the area opens, then it can be neither canceled nor undone',
    (tester) async {
      await _open(tester, _api(state: 'Canceled'));

      expect(
        find.byKey(const Key('customer-subscription-cancel-s-1')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('customer-subscription-uncancel-s-1')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given Portuguese, when the customer cancels at the end of the period, then it is said in Portuguese',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/cancel',
          FakeResponse(200, envelope(_answer(cancelAtPeriodEnd: true))),
        );
      await _open(tester, api, locale: const Locale('pt', 'BR'));

      await _tap(tester, 'customer-subscription-cancel-s-1');
      expect(find.text('Cancelar assinatura?'), findsOneWidget);
      await _tap(tester, 'customer-cancel-at-period-end');

      expect(
        find.text(
          'Sua assinatura continua ativa até 10/04/2027 e então termina.',
        ),
        findsOneWidget,
      );
    },
  );
}
