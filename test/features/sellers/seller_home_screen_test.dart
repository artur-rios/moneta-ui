import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/session/sellers.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

FakeApi _api(List<Map<String, Object?>> sellers) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(200, envelope({'sellers': sellers})),
  );

Session _member() => testSession(role: SessionRole.member);

void main() {
  testWidgets(
    'given a member of a seller, when its area opens, then it shows the seller and suggests what to do first',
    (tester) async {
      final preferences = MemoryPreferences();
      final container = await pumpApp(
        tester,
        _api([membership('s-1', 'Alpha', role: 'Owner')]),
        at: '/sellers/s-1',
        session: _member(),
        preferences: preferences,
      );

      expect(find.text('Alpha'), findsWidgets);
      expect(find.text('Owner · Brazil'), findsOneWidget);
      expect(find.text('Connect a payment account'), findsOneWidget);
      expect(find.text('Create an integration'), findsOneWidget);
      expect(container.read(actingSellerProvider), 's-1');
    },
  );

  testWidgets(
    'given a member of several sellers, when they choose another, then its area opens',
    (tester) async {
      await pumpApp(
        tester,
        _api([
          membership('s-1', 'Alpha'),
          membership('s-2', 'Zeta', role: 'Viewer', state: 'Suspended'),
        ]),
        at: '/sellers/s-1',
        session: _member(),
      );

      await tester.tap(find.byKey(const Key('seller-switcher')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zeta').last);
      await tester.pumpAndSettle();

      expect(find.text('Viewer · Brazil · Suspended'), findsOneWidget);
    },
  );

  testWidgets(
    'given a seller the person is not a member of, when its address is opened, then it says so',
    (tester) async {
      await pumpApp(
        tester,
        _api([membership('s-1', 'Alpha')]),
        at: '/sellers/s-x',
        session: _member(),
      );

      expect(find.text('You are not a member of this seller.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a member of two sellers, when the home page opens, then both are listed to choose from',
    (tester) async {
      await pumpApp(
        tester,
        _api([membership('s-1', 'Alpha'), membership('s-2', 'Zeta')]),
        session: _member(),
      );

      expect(find.text('Your sellers'), findsOneWidget);
      await tester.tap(find.text('Zeta'));
      await tester.pumpAndSettle();

      expect(find.text('Owner · Brazil'), findsOneWidget);
    },
  );

  testWidgets(
    'given a person in no seller, when the home page opens, then it says how to join one',
    (tester) async {
      await pumpApp(tester, _api([]), session: _member());

      expect(
        find.text(
          "You're not a member of any seller yet. Open your invitation's link to create or join one.",
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the platform admin, when the home page opens, then it leads to the platform pages',
    (tester) async {
      final api = _api([])
        ..on(
          'GET /api/platform/seller-invitations',
          FakeResponse(200, {
            ...envelope(<Object?>[]),
            'pageNumber': 1,
            'pageSize': 100,
            'totalItems': 0,
            'totalPages': 0,
            'hasNextPage': false,
          }),
        );
      await pumpApp(tester, api, session: testSession());

      await tester.tap(find.text('Seller invitations'));
      await tester.pumpAndSettle();

      expect(find.text('No seller invitations yet.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a suspended seller, when its area opens, then it says the seller is read-only and why',
    (tester) async {
      await pumpApp(
        tester,
        _api([membership('s-1', 'Alpha', state: 'Suspended')]),
        at: '/sellers/s-1',
        session: _member(),
      );

      expect(
        find.text(
          "Moneta's operator suspended this seller. You can see everything, but change nothing until it is reactivated.",
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given an active seller, when its area opens, then no suspension notice shows',
    (tester) async {
      await pumpApp(
        tester,
        _api([membership('s-1', 'Alpha')]),
        at: '/sellers/s-1',
        session: _member(),
      );

      expect(find.byKey(const Key('seller-suspended')), findsNothing);
    },
  );
}
