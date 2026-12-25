import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/router.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 'c0ffee00-0000-4000-8000-000000000002';
const _page = '/customer-area/sign-in/$_seller';
const _links = 'POST /api/customer-area/$_seller/links';

Future<void> _send(WidgetTester tester, String email) async {
  await tester.enterText(
    find.byKey(const Key('customer-sign-in-email')),
    email,
  );
  await tester.tap(find.byKey(const Key('customer-sign-in-send')));
  await tester.pumpAndSettle();
}

/// UC-38: a customer who comes straight to Moneta asks for a sign-in link by email.
void main() {
  testWidgets(
    'given a desktop window, when the page shows, then the address field spans the panel, as far from either edge',
    (tester) async {
      await pumpApp(tester, FakeApi(), at: _page, size: const Size(1440, 900));

      final panel = tester.getRect(find.byType(BifrostPanel));
      const inset = BifrostSizes.pageInsetExpanded;
      final field = tester.getRect(
        find.byKey(const Key('customer-sign-in-email')),
      );
      expect(field.left, panel.left + inset);
      expect(field.right, panel.right - inset);
    },
  );

  testWidgets(
    'given the sign-in page, when a customer sends their email, then the one answer is shown',
    (tester) async {
      // Given
      final api = FakeApi()..on(_links, FakeResponse(202, envelope(null)));
      await pumpApp(tester, api, at: _page);

      // When (steps 1 and 2)
      await _send(tester, ' ada@example.com ');

      // Then (AF-01: the same answer whether or not the email is known)
      expect(api.requests.single.body, {'email': 'ada@example.com'});
      expect(find.byKey(const Key('customer-sign-in-sent')), findsOneWidget);
      expect(
        find.text(
          'If this email belongs to a customer of this seller, a sign-in link is on its way. It works once, '
          'for 15 minutes.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given an address that is not one, when it is sent, then a valid one is asked for and nothing is sent',
    (tester) async {
      // AF-03
      final api = FakeApi();
      await pumpApp(tester, api, at: _page);

      await _send(tester, 'ada');

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(api.requests, isEmpty);
    },
  );

  testWidgets(
    'given the API refuses the address, when it is sent, then a valid one is asked for',
    (tester) async {
      final api = FakeApi()
        ..on(
          _links,
          FakeResponse(
            400,
            envelope(null, errors: ['Enter a valid email address.']),
          ),
        );
      await pumpApp(tester, api, at: _page);

      await _send(tester, 'ada@example.com');

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.byKey(const Key('customer-sign-in-sent')), findsNothing);
    },
  );

  testWidgets(
    'given an email asked for too often, when it is sent again, then the customer is asked to wait',
    (tester) async {
      // NFR-11
      final api = FakeApi()
        ..on(
          _links,
          FakeResponse(
            429,
            envelope(null, errors: ['Too many requests; try again later.']),
          ),
        );
      await pumpApp(tester, api, at: _page);

      await _send(tester, 'ada@example.com');

      expect(
        find.text(
          'Too many requests for now. Wait a few minutes and try again.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the API is unreachable, when an email is sent, then Moneta is said to be unavailable',
    (tester) async {
      final api = FakeApi()..on(_links, FakeResponse(503, envelope(null)));
      await pumpApp(tester, api, at: _page);

      await _send(tester, 'ada@example.com');

      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('given a link that no longer works and names its seller, when the customer asks for another, then the sign-in '
      'page opens', (tester) async {
    // AF-02 (and UC-37 AF-03)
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
    final container = await pumpApp(
      tester,
      api,
      at: '/customer-area/link/link-token-1?seller=$_seller',
    );

    expect(find.byKey(const Key('customer-link-refused')), findsOneWidget);
    await tester.tap(find.byKey(const Key('customer-link-new')));
    await tester.pumpAndSettle();

    expect(
      container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      _page,
    );
    expect(find.byKey(const Key('customer-sign-in-email')), findsOneWidget);
  });

  testWidgets(
    'given a link that no longer works and names no seller, when it is opened, then no new link is offered',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/customer-area/sessions',
          FakeResponse(410, envelope(null)),
        );
      await pumpApp(tester, api, at: '/customer-area/link/link-token-1');

      expect(find.byKey(const Key('customer-link-refused')), findsOneWidget);
      expect(find.byKey(const Key('customer-link-new')), findsNothing);
    },
  );

  testWidgets(
    'given a customer reading in Portuguese, when they open the sign-in page, then it is in Portuguese',
    (tester) async {
      await pumpApp(tester, FakeApi(), at: _page, locale: const Locale('pt'));

      expect(find.text('Entre na sua área de cobrança'), findsOneWidget);
    },
  );
}
