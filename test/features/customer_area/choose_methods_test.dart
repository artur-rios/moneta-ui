import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _choose = 'PUT /api/customer-area/subscriptions/s-1/methods';

Map<String, Object?> _method(
  String id,
  String last4, {
  String state = 'Usable',
}) => {
  'id': id,
  'kind': 'Card',
  'cardBrand': 'visa',
  'cardLast4': last4,
  'cardExpiry': '2030-12',
  'state': state,
};

Map<String, Object?> _subscription({String state = 'Active'}) => {
  'id': 's-1',
  'state': state,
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
  'backupMethod': null,
};

FakeApi _api({String state = 'Active'}) => FakeApi()
  ..on(
    'GET /api/customer-area/subscriptions',
    FakeResponse(200, envelope([_subscription(state: state)])),
  )
  ..on('GET /api/customer-area/bills', FakeResponse(200, envelope([])))
  ..on(
    'GET /api/customer-area/payment-methods',
    FakeResponse(
      200,
      envelope([
        _method('m-2', '5454'),
        _method('m-3', '0005', state: 'Unusable'),
        _method('m-1', '4242'),
      ]),
    ),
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

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  Size size = const Size(1280, 1600),
}) => pumpApp(
  tester,
  api,
  at: '/customer-area',
  customerStore: MemoryCustomerSessionStore(testCustomerSession()),
  size: size,
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// UC-31 step 6: the customer chooses the default and backup of a subscription.
void main() {
  testWidgets(
    'given a phone, when the customer picks another default card, then the choice is a bottom sheet whose menus open and the API is asked',
    (tester) async {
      final api = _api()
        ..on(
          _choose,
          FakeResponse(
            200,
            envelope({
              'defaultMethod': _method('m-2', '5454'),
              'backupMethod': null,
            }),
          ),
        );
      await _open(tester, api, size: const Size(360, 760));

      await _tap(
        tester,
        find.byKey(const Key('customer-subscription-methods-s-1')),
      );
      expect(find.byType(AlertDialog), findsNothing);
      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(
          of: sheet,
          matching: find.text('Payment methods for Pro'),
        ),
        findsOneWidget,
      );
      await _tap(tester, find.byKey(const Key('choose-default')));
      await _tap(tester, find.textContaining('5454').last);
      expect(tester.takeException(), isNull);
      await _tap(tester, find.byKey(const Key('choose-methods-save')));

      final put = api.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.body, {'defaultMethodId': 'm-2'});
      expect(sheet, findsNothing);
    },
  );

  testWidgets(
    'given saved cards, when the customer picks a backup, then the API is asked and it is said',
    (tester) async {
      final api = _api()
        ..on(
          _choose,
          FakeResponse(
            200,
            envelope({
              'defaultMethod': _method('m-1', '4242'),
              'backupMethod': _method('m-2', '5454'),
            }),
          ),
        );
      await _open(tester, api);

      await _tap(
        tester,
        find.byKey(const Key('customer-subscription-methods-s-1')),
      );
      await _tap(tester, find.byKey(const Key('choose-backup')));
      expect(
        find.descendant(
          of: find.byType(DropdownMenuItem<String?>),
          matching: find.textContaining('0005'),
        ),
        findsNothing,
      );
      await _tap(tester, find.textContaining('5454').last);
      await _tap(tester, find.byKey(const Key('choose-methods-save')));

      final put = api.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.body, {'defaultMethodId': 'm-1', 'backupMethodId': 'm-2'});
      expect(find.text('The payment methods are saved.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a card the API refuses, when the customer saves, then why is said',
    (tester) async {
      final api = _api()
        ..on(
          _choose,
          FakeResponse(
            400,
            envelope(
              null,
              errors: [
                'A card issued in Brazil pays in BRL only: choose another card for this subscription.',
              ],
            ),
          ),
        );
      await _open(tester, api);

      await _tap(
        tester,
        find.byKey(const Key('customer-subscription-methods-s-1')),
      );
      await _tap(tester, find.byKey(const Key('choose-methods-save')));

      expect(
        find.text(
          'A card issued in Brazil pays in reais only: choose another card for this subscription.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a subscription, when the customer adds a card, then the add-card page opens for it',
    (tester) async {
      final api = _api()
        ..on(
          'POST /api/customer-area/payment-methods/setups',
          FakeResponse(
            409,
            envelope(
              null,
              errors: [
                "The seller takes no card payments in this subscription's currency.",
              ],
            ),
          ),
        );
      await _open(tester, api);

      await _tap(
        tester,
        find.byKey(const Key('customer-subscription-add-card-s-1')),
      );

      expect(find.text('Add a card'), findsWidgets);
      expect(find.byKey(const Key('add-card-back')), findsOneWidget);
    },
  );

  testWidgets(
    'given a canceled subscription, when the customer area shows it, then its methods cannot change',
    (tester) async {
      await _open(tester, _api(state: 'Canceled'));

      expect(
        find.byKey(const Key('customer-subscription-methods-s-1')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('customer-subscription-add-card-s-1')),
        findsNothing,
      );
    },
  );
}
