import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/bills/data/api_bill_repository.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/features/checkout/presentation/checkout_screen.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _id = 'b0ffee00-0000-4000-8000-000000000001';
const _api = '/api/bills/$_id';

const _declined = 'The card was declined. Try another card.';
const _notFound = 'No bill has that identifier.';

/// An overdue renewal of the Pro plan: R$ 50,00, due on 10 April 2027.
Map<String, Object?> _bill({String state = 'Open', bool payable = true}) => {
  'id': _id,
  'state': state,
  'payable': payable,
  'sellerName': 'Alpha',
  'productName': 'Pro',
  'subscriptionState': 'PastDue',
  'currency': 'BRL',
  'total': 5000,
  'dueAt': '2027-04-10T12:00:00Z',
  'periodStart': '2027-04-10T12:00:00Z',
  'periodEnd': '2027-05-10T12:00:00Z',
  'lines': [
    {'description': 'Pro', 'quantity': 1, 'amount': 5000},
  ],
};

Map<String, Object?> _answer({
  String state = 'Open',
  bool entry = false,
  String? action,
}) => {
  'bill': _bill(state: state, payable: state == 'Open'),
  'cardEntry': entry
      ? {
          'company': 'stripe',
          'clientKey': 'pk_test',
          'clientData': {'clientSecret': 'seti_secret'},
          'mode': 'Pay',
          'amount': 5000,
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
    ..on('GET $_api', FakeResponse(200, envelope({'bill': _bill()})))
    ..on(
      'POST $_api/card-entry',
      FakeResponse(200, envelope(_answer(entry: true))),
    );
  final fields = <_FakeCardFields>[];

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en', 'US'),
  }) => pumpApp(
    tester,
    api,
    at: '/bills/$_id',
    locale: locale,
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

/// UC-30: the customer pays an overdue bill by card on the page its pay link opens.
void main() {
  testWidgets(
    'given an overdue bill, when its link is opened, then what it is for, its total and its due date show',
    (tester) async {
      await _Harness().pump(tester);

      expect(find.text('Your bill'), findsOneWidget);
      expect(find.text('Sold by Alpha'), findsOneWidget);
      expect(find.text('For 4/10/2027 to 5/10/2027'), findsOneWidget);
      expect(find.text('Due 4/10/2027'), findsOneWidget);
      expect(find.byKey(const Key('bill-pay-by-card')), findsOneWidget);
    },
  );

  testWidgets(
    'given an overdue bill, when a Portuguese browser opens it, then it shows in Portuguese',
    (tester) async {
      await _Harness().pump(tester, locale: const Locale('pt', 'BR'));

      expect(find.text('Sua cobrança'), findsOneWidget);
      expect(find.text('De 10/04/2027 a 10/05/2027'), findsOneWidget);
    },
  );

  testWidgets(
    'given the card fields, when the customer pays, then the token is sent and the bill shows paid',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'POST $_api/payments',
          FakeResponse(200, envelope(_answer(state: 'Paid'))),
        );
      await harness.pump(tester);

      await _tap(tester, 'bill-pay-by-card');
      expect(find.byKey(const Key('fields')), findsOneWidget);
      await _tap(tester, 'bill-pay');

      final pay = harness.api.requests.singleWhere(
        (r) => r.path == '$_api/payments',
      );
      expect(pay.body, {'entryToken': 'ctoken'});
      expect(find.byKey(const Key('bill-paid')), findsOneWidget);
      expect(find.byKey(const Key('bill-pay')), findsNothing);
    },
  );

  testWidgets(
    'given a declined card, when the customer pays, then it is said and the fields load again for another card',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'POST $_api/payments',
          FakeResponse(402, envelope(_answer(), errors: [_declined])),
        );
      await harness.pump(tester);

      await _tap(tester, 'bill-pay-by-card');
      await _tap(tester, 'bill-pay');

      expect(find.text('Your card was declined. Try another card.'), findsOne);
      expect(harness.count('POST $_api/card-entry'), 2);
      expect(find.byKey(const Key('bill-pay')), findsOneWidget);
    },
  );

  testWidgets(
    "given the bank's step, when the customer pays, then it is taken and the outcome read back",
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'POST $_api/payments',
          FakeResponse(202, envelope(_answer(action: 'pi_secret'))),
        )
        ..api.on(
          'POST $_api/refresh',
          FakeResponse(200, envelope(_answer(state: 'Paid'))),
        );
      await harness.pump(tester);

      await _tap(tester, 'bill-pay-by-card');
      await _tap(tester, 'bill-pay');

      expect(harness.fields.single.actions, ['pi_secret']);
      expect(harness.count('POST $_api/refresh'), 1);
      expect(find.byKey(const Key('bill-paid')), findsOneWidget);
    },
  );

  testWidgets(
    'given a payment the company is confirming, when it settles, then the page asks again and shows it paid',
    (tester) async {
      var refreshes = 0;
      final harness = _Harness()
        ..api.on(
          'POST $_api/payments',
          FakeResponse(
            202,
            envelope(_answer(), messages: [BillMessages.processing]),
          ),
        )
        ..api.route(
          'POST $_api/refresh',
          (_) => ++refreshes < 2
              ? FakeResponse(
                  202,
                  envelope(_answer(), messages: [BillMessages.processing]),
                )
              : FakeResponse(200, envelope(_answer(state: 'Paid'))),
        );
      await harness.pump(tester);
      await _tap(tester, 'bill-pay-by-card');

      // The spinner never settles: pump by hand until the page asks again.
      await tester.ensureVisible(find.byKey(const Key('bill-pay')));
      await tester.tap(find.byKey(const Key('bill-pay')));
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final waiting = find
          .byKey(const Key('bill-processing'))
          .evaluate()
          .length;
      await tester.pump(checkoutPollInterval);
      await tester.pump(checkoutPollInterval);
      await tester.pumpAndSettle();

      expect(waiting, 1);
      expect(refreshes, 2);
      expect(find.byKey(const Key('bill-paid')), findsOneWidget);
    },
  );

  testWidgets(
    'given a payment of the bill being confirmed, when the card is asked for, then the customer is told to wait',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'POST $_api/card-entry',
          FakeResponse(
            409,
            envelope(_answer(), errors: [BillMessages.settling]),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, 'bill-pay-by-card');

      expect(
        find.text(
          'A payment of this bill is being confirmed. Try again in a few minutes.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('fields')), findsNothing);
    },
  );

  testWidgets(
    'given a paid, a void or a bill not overdue, when its link is opened, then each says so and offers no card',
    (tester) async {
      for (final (state, payable, key) in [
        ('Paid', false, 'bill-paid'),
        ('Void', false, 'bill-void'),
        ('Open', false, 'bill-not-overdue'),
      ]) {
        final harness = _Harness()
          ..api.on(
            'GET $_api',
            FakeResponse(
              200,
              envelope({'bill': _bill(state: state, payable: payable)}),
            ),
          );
        await harness.pump(tester);

        expect(find.byKey(Key(key)), findsOneWidget, reason: state);
        expect(find.byKey(const Key('bill-pay-by-card')), findsNothing);
      }
    },
  );

  testWidgets(
    'given a link no bill has, when it is opened, then the page says so',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'GET $_api',
          FakeResponse(404, envelope(null, errors: [_notFound])),
        );

      await harness.pump(tester);

      expect(
        find.text('This pay link does not match any bill.'),
        findsOneWidget,
      );
    },
  );
}
