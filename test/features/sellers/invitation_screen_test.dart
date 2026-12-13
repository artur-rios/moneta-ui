import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/session/sellers.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/session/session_controller.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _token = 'tok-1';
const _read = 'GET /api/invitations/$_token';
const _accept = 'POST /api/invitations/$_token/accept';

Map<String, Object?> _open() => envelope({
  'kind': 'Seller',
  'email': 'ada@example.com',
  'expiresAt': DateTime.utc(2026, 12, 20, 12).toIso8601String(),
});

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _openToJoin() => envelope({
  'kind': 'Member',
  'email': 'ada@example.com',
  'expiresAt': DateTime.utc(2026, 12, 20, 12).toIso8601String(),
  'sellerName': "Olga's Shop",
  'role': 'Admin',
});

Future<void> _fill(
  WidgetTester tester, {
  String name = "Ada's Shop",
  String? country = 'Brazil',
}) async {
  await tester.enterText(find.byKey(const Key('seller-name')), name);
  if (country != null) {
    // Typing filters the long list down to the country, as a person would.
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('seller-country')),
        matching: find.byType(TextField),
      ),
      country,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, country));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(const Key('accept-invitation')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given an open invitation and nobody signed in, when its link is opened, then it asks to sign in or register first',
    (tester) async {
      final api = FakeApi()..on(_read, FakeResponse(200, _open()));

      await pumpApp(tester, api, at: '/invitations/$_token');

      expect(
        find.text("You're invited to create a seller on Moneta."),
        findsOneWidget,
      );
      expect(find.textContaining('ada@example.com'), findsWidgets);
      expect(find.byKey(const Key('seller-name')), findsNothing);
      await tester.tap(find.byKey(const Key('invitation-sign-in')));
      await tester.pumpAndSettle();
      expect(find.text('Sign in with your Heimdall account.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the invitee signed in, when they name the seller and accept, then its area opens and it is the one acted in',
    (tester) async {
      final preferences = MemoryPreferences();
      var created = false;
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..route(_accept, (_) {
          created = true;
          return FakeResponse(201, envelope(membership('s-9', "Ada's Shop")));
        })
        ..route(
          'GET /api/me/sellers',
          (_) => FakeResponse(
            200,
            envelope({
              'sellers': [if (created) membership('s-9', "Ada's Shop")],
            }),
          ),
        );
      final container = await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        session: _member(),
        preferences: preferences,
      );

      await _fill(tester);

      expect(api.requests.firstWhere((r) => r.method == 'POST').body, {
        'name': "Ada's Shop",
        'country': 'BR',
      });
      expect(container.read(actingSellerProvider), 's-9');
      expect(find.text("Ada's Shop"), findsWidgets);
      expect(find.text('Connect a payment account'), findsOneWidget);
    },
  );

  final unusable = <String, String>{
    'This invitation was already used.': 'This invitation was already used. Ask whoever invited you for a new one.',
    'This invitation was already revoked.':
        'This invitation was revoked. Ask whoever invited you for a new one.',
    'This invitation has already expired.':
        'This invitation has expired. Ask whoever invited you for a new one.',
  };
  for (final MapEntry(key: error, value: message) in unusable.entries) {
    testWidgets(
      'given an invitation the API calls "$error", when its link is opened, then it says to ask for a new one',
      (tester) async {
        final api = FakeApi()
          ..on(_read, FakeResponse(409, envelope(null, errors: [error])));

        await pumpApp(tester, api, at: '/invitations/$_token');

        expect(find.text(message), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given a link no invitation has, when it is opened, then it says the invitation does not exist',
    (tester) async {
      final api = FakeApi()
        ..on(
          _read,
          FakeResponse(
            404,
            envelope(null, errors: ['This invitation does not exist.']),
          ),
        );

      await pumpApp(tester, api, at: '/invitations/$_token');

      expect(find.text('This invitation does not exist.'), findsOneWidget);
    },
  );

  testWidgets(
    'given someone signed in with another address, when they accept, then it says so and offers to sign out',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _accept,
          FakeResponse(
            403,
            envelope(
              null,
              errors: ['This invitation was sent to another address.'],
            ),
          ),
        );
      final container = await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        session: _member(),
      );

      await _fill(tester);
      expect(
        find.text(
          'This invitation was sent to ada@example.com. Sign in with that address.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('invitation-sign-out')));
      await tester.pumpAndSettle();

      expect(container.read(sessionProvider), isNull);
      expect(find.byKey(const Key('invitation-sign-in')), findsOneWidget);
    },
  );

  testWidgets(
    'given the API refuses the fields, when accepted, then each field says why',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _accept,
          FakeResponse(
            400,
            envelope(
              null,
              errors: [
                'Name must be at most 100 characters.',
                'Country must be an ISO 3166-1 alpha-2 code.',
              ],
            ),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        session: _member(),
      );

      await _fill(tester);

      expect(find.text('At most 100 characters'), findsOneWidget);
      expect(find.text('Choose a country from the list'), findsOneWidget);
    },
  );

  testWidgets('given an empty form, when accepted, then nothing is sent', (
    tester,
  ) async {
    final api = FakeApi()..on(_read, FakeResponse(200, _open()));
    await pumpApp(tester, api, at: '/invitations/$_token', session: _member());

    await _fill(tester, name: '', country: null);

    expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    expect(find.text('Required'), findsNWidgets(2));
  });

  testWidgets(
    'given Heimdall unavailable, when accepted, then it says to try later',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _accept,
          FakeResponse(
            503,
            envelope(
              null,
              errors: ['Heimdall is unavailable. Try again later.'],
            ),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        session: _member(),
      );

      await _fill(tester);

      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a Brazilian browser, when the invitation opens, then the countries are in Portuguese',
    (tester) async {
      final api = FakeApi()..on(_read, FakeResponse(200, _open()));
      await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        session: _member(),
        locale: const Locale('pt', 'BR'),
      );

      await tester.tap(find.byKey(const Key('seller-country')));
      await tester.pumpAndSettle();

      expect(find.text('Brasil'), findsWidgets);
      expect(find.byType(MenuItemButton), findsWidgets);
    },
  );

  group('a member invitation (UC-05)', () {
    testWidgets(
      'given nobody signed in, when its link is opened, then it names the seller and role and asks to sign in first',
      (tester) async {
        final api = FakeApi()..on(_read, FakeResponse(200, _openToJoin()));

        await pumpApp(tester, api, at: '/invitations/$_token');

        expect(
          find.text("You're invited to join Olga's Shop on Moneta as Admin."),
          findsOneWidget,
        );
        expect(find.byKey(const Key('invitation-sign-in')), findsOneWidget);
        expect(find.byKey(const Key('seller-name')), findsNothing);
      },
    );

    testWidgets(
      'given the invitee signed in, when they join, then the seller is theirs and its area opens as the one acted in',
      (tester) async {
        var joined = false;
        final api = FakeApi()
          ..on(_read, FakeResponse(200, _openToJoin()))
          ..route(_accept, (_) {
            joined = true;
            return FakeResponse(
              201,
              envelope(membership('s-7', "Olga's Shop", role: 'Admin')),
            );
          })
          ..route(
            'GET /api/me/sellers',
            (_) => FakeResponse(
              200,
              envelope({
                'sellers': [
                  if (joined) membership('s-7', "Olga's Shop", role: 'Admin'),
                ],
              }),
            ),
          );
        final container = await pumpApp(
          tester,
          api,
          at: '/invitations/$_token',
          session: _member(),
          preferences: MemoryPreferences(),
        );

        expect(find.byKey(const Key('seller-name')), findsNothing);
        await tester.tap(find.byKey(const Key('accept-invitation')));
        await tester.pumpAndSettle();

        expect(
          api.requests.firstWhere((r) => r.method == 'POST').body,
          isEmpty,
        );
        expect(container.read(actingSellerProvider), 's-7');
        expect(find.text("Olga's Shop"), findsWidgets);
        expect(find.byKey(const Key('open-team')), findsOneWidget);
      },
    );

    final refusals = <String, (int, String)>{
      'This invitation was sent to another address.': (
        403,
        'This invitation was sent to ada@example.com. Sign in with that address.',
      ),
      'You are already a member of this seller.': (
        409,
        'You are already a member of this seller.',
      ),
      'This invitation was already used.': (
        409,
        'This invitation was already used. Ask whoever invited you for a new one.',
      ),
    };
    for (final MapEntry(key: error, value: (status, message))
        in refusals.entries) {
      testWidgets(
        'given the API answers "$error", when the invitee joins, then the page says so',
        (tester) async {
          final api = FakeApi()
            ..on(_read, FakeResponse(200, _openToJoin()))
            ..on(
              _accept,
              FakeResponse(status, envelope(null, errors: [error])),
            );
          await pumpApp(
            tester,
            api,
            at: '/invitations/$_token',
            session: _member(),
          );

          await tester.tap(find.byKey(const Key('accept-invitation')));
          await tester.pumpAndSettle();

          expect(find.text(message), findsOneWidget);
          expect(
            find.byKey(const Key('invitation-sign-out')),
            status == 403 ? findsOneWidget : findsNothing,
          );
        },
      );
    }
  });
}
