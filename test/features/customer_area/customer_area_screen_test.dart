import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/router.dart';
import 'package:moneta_ui/shared/leave.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

/// UC-37: an app's session link opens the customer's area, which links back to the app.
void main() {
  Map<String, Object?> opened({
    String? returnUrl = 'https://app.example.com/account',
  }) => envelope({
    'token': 'customer-token-1',
    'customerId': 'c0ffee00-0000-4000-8000-000000000001',
    'customerName': 'Ada',
    'customerEmail': 'ada@example.com',
    'sellerId': 'c0ffee00-0000-4000-8000-000000000002',
    'sellerName': 'Shop',
    'returnUrl': returnUrl,
  });

  testWidgets(
    'given a session link, when it is opened, then the area opens with a way back to the app',
    (tester) async {
      // Given
      final api = FakeApi()
        ..on('POST /api/customer-area/sessions', FakeResponse(201, opened()));
      final customers = MemoryCustomerSessionStore();
      final left = <Uri>[];

      // When (step 4)
      final container = await pumpApp(
        tester,
        api,
        at: '/customer-area/link/link-token-1',
        customerStore: customers,
        overrides: [
          leaveProvider.overrideWithValue((address) async => left.add(address)),
        ],
      );

      // Then (step 5, FR-CA-07)
      expect(
        api.requests.firstWhere((request) => request.method == 'POST').body,
        {'token': 'link-token-1'},
      );
      expect(customers.session?.token, 'customer-token-1');
      expect(
        container
            .read(routerProvider)
            .routerDelegate
            .currentConfiguration
            .uri
            .path,
        '/customer-area',
      );
      expect(find.text('Shop'), findsOneWidget);
      expect(find.text('Hello, Ada'), findsOneWidget);

      await tester.tap(find.byKey(const Key('customer-area-back')));
      await tester.pumpAndSettle();

      expect(left, [Uri.parse('https://app.example.com/account')]);
    },
  );

  testWidgets(
    'given a link without a return address, when it is opened, then the area offers no way back',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/customer-area/sessions',
          FakeResponse(201, opened(returnUrl: null)),
        );

      await pumpApp(tester, api, at: '/customer-area/link/link-token-1');

      expect(find.text('Hello, Ada'), findsOneWidget);
      expect(find.byKey(const Key('customer-area-back')), findsNothing);
    },
  );

  testWidgets(
    'given a used or expired link, when it is opened, then the page says so and no session opens',
    (tester) async {
      // AF-03
      final api = FakeApi()
        ..on(
          'POST /api/customer-area/sessions',
          FakeResponse(
            410,
            envelope(
              null,
              errors: ['This link was already used or has expired.'],
            ),
          ),
        );
      final customers = MemoryCustomerSessionStore();

      await pumpApp(
        tester,
        api,
        at: '/customer-area/link/link-token-1',
        customerStore: customers,
      );

      expect(find.byKey(const Key('customer-link-refused')), findsOneWidget);
      expect(
        find.textContaining('already used or has expired'),
        findsOneWidget,
      );
      expect(customers.session, isNull);
    },
  );

  testWidgets(
    'given the API unreachable, when a link is opened, then the page asks to try again',
    (tester) async {
      final api = FakeApi()
        ..on('POST /api/customer-area/sessions', const FakeResponse(503));

      await pumpApp(tester, api, at: '/customer-area/link/link-token-1');

      expect(
        find.byKey(const Key('customer-link-unavailable')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a customer session, when the area is opened again, then it shows without a new link',
    (tester) async {
      final api = FakeApi();

      await pumpApp(
        tester,
        api,
        at: '/customer-area',
        customerStore: MemoryCustomerSessionStore(testCustomerSession()),
      );

      expect(find.text('Hello, Ada'), findsOneWidget);
      expect(
        api.requests.where((request) => request.method == 'POST'),
        isEmpty,
      );
    },
  );

  testWidgets(
    'given no customer session, when the area is opened, then it says the session has ended',
    (tester) async {
      await pumpApp(tester, FakeApi(), at: '/customer-area');

      expect(find.byKey(const Key('customer-area-no-session')), findsOneWidget);
    },
  );

  testWidgets(
    'given a customer in Brazil, when the link opens the area in Portuguese, then it greets them in Portuguese',
    (tester) async {
      final api = FakeApi()
        ..on('POST /api/customer-area/sessions', FakeResponse(201, opened()));

      await pumpApp(
        tester,
        api,
        at: '/customer-area/link/link-token-1',
        locale: const Locale('pt', 'BR'),
      );

      expect(find.text('Olá, Ada'), findsOneWidget);
      expect(find.text('Voltar para Shop'), findsOneWidget);
    },
  );
}
