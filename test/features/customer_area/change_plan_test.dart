import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _scheduled = 'The change is scheduled for the next renewal.';
const _declined =
    'The card could not be charged for the change, so nothing changed. Try again, or choose another card.';

Map<String, Object?> _subscription({String state = 'Active'}) => {
  'id': 's-1',
  'state': state,
  'productName': 'Pro',
  'priceId': 'p-1',
  'currency': 'BRL',
  'unitAmount': 1000,
  'interval': 'Monthly',
  'perSeat': true,
  'quantity': 2,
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
  'defaultMethod': null,
  'backupMethod': null,
};

Map<String, Object?> _option(
  String id,
  String product,
  int amount, {
  bool current = false,
}) => {
  'id': id,
  'productName': product,
  'interval': 'Monthly',
  'amount': amount,
  'currency': 'BRL',
  'perSeat': true,
  'current': current,
};

Map<String, Object?> _changed({String priceId = 'p-2', int? charged}) => {
  'subscription': {
    'id': 's-1',
    'customerId': 'c-1',
    'priceId': priceId,
    'quantity': 2,
    'couponCode': null,
    'currency': 'BRL',
    'state': 'Active',
    'givesAccess': true,
    'currentPeriodStart': '2027-03-10T12:00:00Z',
    'currentPeriodEnd': '2027-04-10T12:00:00Z',
    'trialEnd': null,
    'cancelAtPeriodEnd': false,
    'canceledAt': null,
    'suspendedAt': null,
    'scheduledPriceId': null,
    'scheduledQuantity': null,
    'metadata': <String, String>{},
  },
  'bill': charged == null
      ? null
      : {
          'id': 'b-2',
          'customerId': 'c-1',
          'subscriptionId': 's-1',
          'reason': 'Change',
          'currency': 'BRL',
          'total': charged,
          'dueAt': '2027-03-25T12:00:00Z',
          'state': 'Paid',
          'paidAt': '2027-03-25T12:00:00Z',
          'periodStart': '2027-03-25T12:00:00Z',
          'periodEnd': '2027-04-10T12:00:00Z',
          'lines': [
            {'description': 'Max, prorated', 'quantity': 2, 'amount': charged},
          ],
        },
};

FakeApi _api({String state = 'Active'}) => FakeApi()
  ..on(
    'GET /api/customer-area/subscriptions',
    FakeResponse(200, envelope([_subscription(state: state)])),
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
  )
  ..on(
    'GET /api/customer-area/subscriptions/s-1/prices',
    FakeResponse(
      200,
      envelope([
        _option('p-1', 'Pro', 1000, current: true),
        _option('p-2', 'Max', 2000),
      ]),
    ),
  );

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  Locale locale = const Locale('en', 'US'),
}) => pumpApp(
  tester,
  api,
  at: '/customer-area',
  locale: locale,
  customerStore: MemoryCustomerSessionStore(testCustomerSession()),
);

Future<void> _openDialog(WidgetTester tester) async {
  final button = find.byKey(const Key('customer-subscription-change-s-1'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String option) async {
  await tester.tap(find.byKey(const Key('customer-change-price')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('customer-change-confirm')));
  await tester.pumpAndSettle();
}

/// UC-28: the customer moves a subscription to another price or number of seats from the customer area.
void main() {
  testWidgets(
    'given an active subscription, when the customer moves to a dearer price, then the API is asked and the charge is said',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/change',
          FakeResponse(200, envelope(_changed(charged: 1000))),
        );
      await _open(tester, api);

      await _openDialog(tester);
      expect(find.text('Pro, R\$10.00 a month (current)'), findsOneWidget);
      await _choose(tester, 'Max, R\$20.00 a month');
      await _confirm(tester);

      final change = api.requests.singleWhere(
        (request) => request.method == 'POST',
      );
      expect(change.body, {'priceId': 'p-2', 'quantity': 2});
      expect(find.byKey(const Key('customer-change-confirm')), findsNothing);
      expect(
        find.text('Your plan changed, and your card was charged R\$10.00.'),
        findsOneWidget,
      );
      expect(
        api.requests
            .where(
              (request) =>
                  request.path == '/api/customer-area/subscriptions' &&
                  request.method == 'GET',
            )
            .length,
        2,
      );
    },
  );

  testWidgets(
    'given a per-seat price, when the customer changes the seats, then the new number is sent',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/change',
          FakeResponse(200, envelope(_changed(priceId: 'p-1', charged: 500))),
        );
      await _open(tester, api);

      await _openDialog(tester);
      await tester.enterText(
        find.byKey(const Key('customer-change-seats')),
        '3',
      );
      await _confirm(tester);

      expect(
        api.requests.singleWhere((request) => request.method == 'POST').body,
        {'priceId': 'p-1', 'quantity': 3},
      );
    },
  );

  testWidgets(
    'given no seats typed, when the customer confirms, then they are asked for a number and nothing is sent',
    (tester) async {
      final api = _api();
      await _open(tester, api);

      await _openDialog(tester);
      await tester.enterText(
        find.byKey(const Key('customer-change-seats')),
        '',
      );
      await _confirm(tester);

      expect(find.text('Enter 1 seat or more.'), findsOneWidget);
      expect(
        api.requests.where((request) => request.method == 'POST'),
        isEmpty,
      );
    },
  );

  testWidgets(
    'given a cheaper price, when the customer moves to it, then they are told it applies at the renewal',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/change',
          FakeResponse(
            200,
            envelope(_changed(priceId: 'p-1'), messages: [_scheduled]),
          ),
        );
      await _open(tester, api);

      await _openDialog(tester);
      await _choose(tester, 'Max, R\$20.00 a month');
      await _confirm(tester);

      expect(
        find.text('The change applies at your next renewal.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the card is declined, when the customer changes, then the dialog stays and says nothing changed',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/change',
          FakeResponse(402, envelope(null, errors: [_declined])),
        );
      await _open(tester, api);

      await _openDialog(tester);
      await _choose(tester, 'Max, R\$20.00 a month');
      await _confirm(tester);

      expect(find.byKey(const Key('customer-change-confirm')), findsOneWidget);
      expect(
        find.text(
          'Your card was declined, so nothing changed. Try again, or use another card.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a charge awaiting confirmation, when the customer changes, then they are told it applies once confirmed',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/subscriptions/s-1/change',
          FakeResponse(
            202,
            envelope(
              _changed(priceId: 'p-1'),
              messages: ['The change applies once its payment is confirmed.'],
            ),
          ),
        );
      await _open(tester, api);

      await _openDialog(tester);
      await _choose(tester, 'Max, R\$20.00 a month');
      await _confirm(tester);

      expect(
        find.text(
          "Your card's payment is being confirmed; your plan changes once it is.",
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a past-due subscription, when the area opens, then it still offers a change',
    (tester) async {
      await _open(tester, _api(state: 'PastDue'));

      expect(
        find.byKey(const Key('customer-subscription-change-s-1')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a suspended subscription, when the area opens, then it offers no change',
    (tester) async {
      await _open(tester, _api(state: 'Suspended'));

      expect(
        find.byKey(const Key('customer-subscription-change-s-1')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given a canceled subscription, when the area opens, then it offers no change',
    (tester) async {
      await _open(tester, _api(state: 'Canceled'));

      expect(
        find.byKey(const Key('customer-subscription-change-s-1')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given Portuguese, when the dialog opens, then it speaks Portuguese',
    (tester) async {
      await _open(tester, _api(), locale: const Locale('pt', 'BR'));

      expect(find.text('Mudar plano'), findsOneWidget);
      await _openDialog(tester);

      expect(find.textContaining('(atual)'), findsOneWidget);
      expect(find.text('Assentos'), findsOneWidget);
    },
  );
}
