import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';

import '../../support/fake_api.dart';
import '../../support/fake_stripe.dart';
import '../../support/pump_app.dart';

const _setups = 'POST /api/customer-area/payment-methods/setups';
const _save = 'POST /api/customer-area/payment-methods';
const _entry =
    'POST /api/customer-area/payment-methods/setups/set-1/card-entry';
const _refresh = 'POST /api/customer-area/payment-methods/setups/set-1/refresh';

Map<String, Object?> _answer({
  bool entry = false,
  bool saved = false,
  String? action,
}) => {
  'setup': {
    'id': 'set-1',
    'subscriptionId': 's-1',
    'currency': 'BRL',
    'method': saved
        ? {
            'id': 'm-9',
            'kind': 'Card',
            'cardBrand': 'mastercard',
            'cardLast4': '5454',
            'cardExpiry': '2031-01',
            'state': 'Usable',
          }
        : null,
  },
  'cardEntry': entry
      ? {
          'company': 'stripe',
          'clientKey': 'pk_test',
          'clientData': {'clientSecret': 'seti_secret'},
          'mode': 'Save',
          'amount': 0,
          'currency': 'BRL',
        }
      : null,
  'customerAction': action,
};

class _FakeCardFields implements CardFields {
  final actions = <String>[];

  @override
  Widget view(CardEntry entry, String languageCode) =>
      Text('fields of ${entry.company}', key: const Key('fields'));

  @override
  Future<String> tokenize() async => 'ctoken';

  @override
  Future<void> handleCustomerAction(String action) async => actions.add(action);

  @override
  void dispose() {}
}

class _Harness {
  final api = FakeApi()
    ..on(_setups, FakeResponse(200, envelope(_answer(entry: true))))
    ..on(_entry, FakeResponse(200, envelope(_answer(entry: true))));
  final fields = <_FakeCardFields>[];

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en', 'US'),
  }) => pumpApp(
    tester,
    api,
    at: '/customer-area/subscriptions/s-1/cards/new',
    locale: locale,
    customerStore: MemoryCustomerSessionStore(testCustomerSession()),
    overrides: [
      cardFieldsProvider.overrideWithValue((company) {
        final made = _FakeCardFields();
        fields.add(made);
        return made;
      }),
    ],
  );

  int count(String route) => api.requests
      .where((request) => '${request.method} ${request.path}' == route)
      .length;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// UC-31 steps 1 to 5: the customer adds a card for a subscription.
void main() {
  testWidgets(
    'given a subscription, when the customer types a card and saves it, then the card is saved and named',
    (tester) async {
      final harness = _Harness()
        ..api.on(_save, FakeResponse(200, envelope(_answer(saved: true))));
      await harness.pump(tester);

      final start = harness.api.requests.singleWhere(
        (r) => r.path == '/api/customer-area/payment-methods/setups',
      );
      expect(start.body, {'subscriptionId': 's-1'});
      expect(find.byKey(const Key('fields')), findsOneWidget);
      await _tap(tester, 'add-card-save');

      final save = harness.api.requests.singleWhere(
        (r) => r.path == '/api/customer-area/payment-methods',
      );
      expect(save.body, {'setupId': 'set-1', 'entryToken': 'ctoken'});
      expect(find.textContaining('Mastercard •••• 5454'), findsOneWidget);
      expect(find.byKey(const Key('add-card-save')), findsNothing);
    },
  );

  testWidgets(
    'given a declined card, when it is saved, then it is said and the fields load again for another card',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          _save,
          FakeResponse(
            402,
            envelope(
              null,
              errors: ['The card was declined. Try another card.'],
            ),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, 'add-card-save');

      expect(find.text('Your card was declined. Try another card.'), findsOne);
      expect(harness.count(_entry), 1);
      expect(find.byKey(const Key('add-card-save')), findsOneWidget);
    },
  );

  testWidgets(
    "given the bank's step, when the card is saved, then it is taken and the card read back",
    (tester) async {
      final harness = _Harness()
        ..api.on(_save, FakeResponse(202, envelope(_answer(action: 'seti_x'))))
        ..api.on(_refresh, FakeResponse(200, envelope(_answer(saved: true))));
      await harness.pump(tester);

      await _tap(tester, 'add-card-save');

      expect(harness.fields.single.actions, ['seti_x']);
      expect(find.byKey(const Key('add-card-saved')), findsOneWidget);
    },
  );

  testWidgets(
    'given a card issued in Brazil on a subscription in dollars, when it is saved, then why is said',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          _save,
          FakeResponse(
            402,
            envelope(
              null,
              errors: [
                'A card issued in Brazil pays in BRL only, so it cannot pay this subscription. Use a card issued elsewhere.',
              ],
            ),
          ),
        );
      await harness.pump(tester, locale: const Locale('pt', 'BR'));

      await _tap(tester, 'add-card-save');

      expect(find.textContaining('paga somente em reais'), findsOneWidget);
    },
  );

  testWidgets(
    'given a canceled subscription, when the page opens, then it says so and shows no card fields',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          _setups,
          FakeResponse(
            409,
            envelope(
              null,
              errors: [
                'This subscription is canceled; its payment methods no longer change.',
              ],
            ),
          ),
        );
      await harness.pump(tester);

      expect(
        find.text(
          'This subscription is canceled, so its payment methods no longer change.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('fields')), findsNothing);
    },
  );

  testWidgets(
    "given Stripe's fields shown on a phone, when the phone turns to landscape and back, then the page element holding Stripe's frame is the one first created",
    (tester) async {
      final stripe = FakeStripe();
      addTearDown(stripe.dispose);
      await pumpApp(
        tester,
        _Harness().api,
        at: '/customer-area/subscriptions/s-1/cards/new',
        customerStore: MemoryCustomerSessionStore(testCustomerSession()),
        size: const Size(360, 760),
        overrides: [
          cardFieldsProvider.overrideWithValue((company) => stripe.fields()),
        ],
      );
      expect(stripe.hosts, 1);

      for (final size in const [Size(760, 360), Size(360, 760)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();

        expect(stripe.hosts, 1, reason: '$size');
        expect(stripe.mounts, hasLength(1), reason: '$size');
        expect(stripe.destroyed, 0, reason: '$size');
        expect(find.byKey(const Key('add-card-save')), findsOneWidget);
      }
    },
  );
}
