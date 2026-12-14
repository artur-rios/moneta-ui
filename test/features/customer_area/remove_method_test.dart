import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _remove = 'DELETE /api/customer-area/payment-methods/m-2';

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

FakeApi _api() => FakeApi()
  ..on('GET /api/customer-area/subscriptions', FakeResponse(200, envelope([])))
  ..on('GET /api/customer-area/bills', FakeResponse(200, envelope([])))
  ..on(
    'GET /api/customer-area/payment-methods',
    FakeResponse(
      200,
      envelope([
        _method('m-2', '5454'),
        _method('m-3', '0005', state: 'Unusable'),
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
  Locale locale = const Locale('en', 'US'),
}) => pumpApp(
  tester,
  api,
  at: '/customer-area',
  locale: locale,
  customerStore: MemoryCustomerSessionStore(testCustomerSession()),
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

int _count(FakeApi api, String method, String path) =>
    api.requests.where((r) => r.method == method && r.path == path).length;

/// UC-32: the customer removes a saved card.
void main() {
  testWidgets(
    'given saved cards, when the customer removes one and confirms, then the API removes it and the cards are read again',
    (tester) async {
      final api = _api()
        ..on(
          _remove,
          FakeResponse(200, envelope({'method': _method('m-2', '5454')})),
        );
      await _open(tester, api);

      await _tap(tester, find.byKey(const Key('customer-method-remove-m-2')));
      expect(find.text('Remove Visa •••• 5454, expires 12/2030?'), findsOne);
      await _tap(
        tester,
        find.byKey(const Key('customer-method-remove-confirm')),
      );

      expect(
        _count(api, 'DELETE', '/api/customer-area/payment-methods/m-2'),
        1,
      );
      expect(_count(api, 'GET', '/api/customer-area/payment-methods'), 2);
      expect(_count(api, 'GET', '/api/customer-area/subscriptions'), 2);
      expect(find.text('The card is removed.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the confirmation, when the customer cancels it, then nothing is removed',
    (tester) async {
      final api = _api();
      await _open(tester, api);

      await _tap(tester, find.byKey(const Key('customer-method-remove-m-2')));
      await _tap(tester, find.text('Cancel'));

      expect(
        _count(api, 'DELETE', '/api/customer-area/payment-methods/m-2'),
        0,
      );
    },
  );

  testWidgets(
    'given a card no longer saved, when the customer removes it, then they are told',
    (tester) async {
      final api = _api()
        ..on(
          _remove,
          FakeResponse(
            404,
            envelope(
              null,
              errors: ['No saved payment method of yours has that identifier.'],
            ),
          ),
        );
      await _open(tester, api);

      await _tap(tester, find.byKey(const Key('customer-method-remove-m-2')));
      await _tap(
        tester,
        find.byKey(const Key('customer-method-remove-confirm')),
      );

      expect(find.text('This card is no longer saved.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a card its company reported removed, when the customer area shows it, then it says it can no longer be charged',
    (tester) async {
      await _open(tester, _api(), locale: const Locale('pt', 'BR'));

      expect(find.text('Cartões salvos'), findsOneWidget);
      expect(find.text('Não pode mais ser cobrado'), findsOneWidget);
    },
  );
}
