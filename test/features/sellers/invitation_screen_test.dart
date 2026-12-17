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
const _account = 'POST /api/invitations/$_token/account';

Map<String, Object?> _signedIn() => envelope(
  {
    'token': 'token-9',
    'expiresAt': testNow.add(const Duration(hours: 1)).toIso8601String(),
    'role': 'Member',
    'requiresTwoFactor': false,
  },
  messages: ['Signed in.'],
);

Future<void> _createAccount(
  WidgetTester tester, {
  String password = 'a-long-password',
  String? confirm,
}) async {
  await tester.enterText(find.byKey(const Key('account-name')), 'Ada Lovelace');
  await tester.enterText(find.byKey(const Key('account-password')), password);
  await tester.enterText(
    find.byKey(const Key('account-confirm')),
    confirm ?? password,
  );
  await tester.tap(find.byKey(const Key('create-account')));
  await tester.pumpAndSettle();
}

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
    'given the API asks for a second factor, when the account is created, then sign-in opens at its code step and answers that challenge',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _account,
          FakeResponse(
            200,
            envelope({
              'requiresTwoFactor': true,
              'challengeToken': 'challenge-7',
              'availableMethods': ['Email'],
            }),
          ),
        )
        ..on(
          'POST /api/auth/two-factor/verify',
          FakeResponse(200, _signedIn()),
        );
      final container = await pumpApp(tester, api, at: '/invitations/$_token');

      await _createAccount(tester);

      expect(find.text('Two-step verification'), findsOneWidget);
      expect(find.byKey(const Key('sign-in-code')), findsOneWidget);
      expect(
        find.text('Your account was created. Finish signing in to continue.'),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(const Key('sign-in-code')), '123456');
      await tester.tap(find.byKey(const Key('sign-in-submit')));
      await tester.pumpAndSettle();

      expect(api.requests.lastWhere((r) => r.path.endsWith('/verify')).body, {
        'challengeToken': 'challenge-7',
        'code': '123456',
      });
      expect(container.read(sessionProvider)?.token, 'token-9');
    },
  );

  testWidgets(
    'given a signed-out invitee, when the invitation opens, then the account form shows the address read-only',
    (tester) async {
      final api = FakeApi()..on(_read, FakeResponse(200, _open()));

      await pumpApp(tester, api, at: '/invitations/$_token');

      expect(
        find.text("You're invited to create a seller on Moneta."),
        findsOneWidget,
      );
      expect(find.text('Create your account'), findsOneWidget);
      final address = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('account-email')),
          matching: find.byType(TextField),
        ),
      );
      expect(address.controller?.text, 'ada@example.com');
      expect(address.readOnly, isTrue);
      expect(find.byKey(const Key('seller-name')), findsNothing);
      expect(find.textContaining('Heimdall'), findsNothing);
    },
  );

  testWidgets(
    'given the account form, when choosing I already have an account, then sign-in opens with the address',
    (tester) async {
      final api = FakeApi()..on(_read, FakeResponse(200, _open()));
      await pumpApp(tester, api, at: '/invitations/$_token');

      await tester.tap(find.byKey(const Key('already-have-account')));
      await tester.pumpAndSettle();

      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
      expect(find.text('ada@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'given the account form, when the passwords differ, then it says they do not match and calls nothing',
    (tester) async {
      final api = FakeApi()..on(_read, FakeResponse(200, _open()));
      await pumpApp(tester, api, at: '/invitations/$_token');

      await _createAccount(tester, confirm: 'another-password');

      expect(find.text('The passwords do not match.'), findsOneWidget);
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );

  testWidgets(
    'given the account is created, when the API answers a token, then the accept step shows',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(_account, FakeResponse(200, _signedIn()))
        ..on(
          'GET /api/me/sellers',
          FakeResponse(200, envelope({'sellers': <Object?>[]})),
        );
      final store = MemorySessionStore();
      await pumpApp(tester, api, at: '/invitations/$_token', store: store);

      await _createAccount(tester);

      expect(api.requests.firstWhere((r) => r.method == 'POST').body, {
        'name': 'Ada Lovelace',
        'password': 'a-long-password',
      });
      expect(find.byKey(const Key('seller-name')), findsOneWidget);
      expect(find.byKey(const Key('accept-invitation')), findsOneWidget);
      expect(store.session?.token, 'token-9');
    },
  );

  testWidgets(
    'given the API answers already-has-an-account, when submitting, then sign-in shows with that message',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _account,
          FakeResponse(
            409,
            envelope(
              null,
              errors: ['This address already has an account. Sign in instead.'],
            ),
          ),
        );
      await pumpApp(tester, api, at: '/invitations/$_token');

      await _createAccount(tester);

      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
      expect(
        find.text('This address already has an account. Sign in instead.'),
        findsOneWidget,
      );
      expect(find.text('ada@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'given the API answers a password field error, when submitting, then it shows under the password',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _account,
          FakeResponse(
            400,
            envelope(null, errors: ['Password must be at least 8 characters.']),
          ),
        );
      await pumpApp(tester, api, at: '/invitations/$_token');

      await _createAccount(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('account-password')),
          matching: find.text('Password must be at least 8 characters.'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given Heimdall refuses the name and the password in Portuguese, when submitting, then each shows translated under its field',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _account,
          FakeResponse(
            400,
            envelope(
              null,
              errors: [
                'Name must be at most 200 characters.',
                'Password must be at least 8 characters.',
              ],
            ),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        locale: const Locale('pt', 'BR'),
      );

      await _createAccount(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('account-name')),
          matching: find.text('O nome deve ter no máximo 200 caracteres.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('account-password')),
          matching: find.text('A senha deve ter pelo menos 8 caracteres.'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a field message the page does not know, when submitting, then it shows as the API wrote it',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _account,
          FakeResponse(
            400,
            envelope(null, errors: ['Password must not be a common one.']),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '/invitations/$_token',
        locale: const Locale('pt', 'BR'),
      );

      await _createAccount(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('account-password')),
          matching: find.text('Password must not be a common one.'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the API says the invitation can no longer create an account, when submitting, then it says to ask for a new one',
    (tester) async {
      final api = FakeApi()
        ..on(_read, FakeResponse(200, _open()))
        ..on(
          _account,
          FakeResponse(
            409,
            envelope(
              null,
              errors: [
                'This invitation can no longer create an account. Ask for a new one.',
              ],
            ),
          ),
        );
      await pumpApp(tester, api, at: '/invitations/$_token');

      await _createAccount(tester);

      expect(
        find.text(
          'This invitation can no longer create an account. Ask for a new one.',
        ),
        findsOneWidget,
      );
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
      expect(find.byKey(const Key('already-have-account')), findsOneWidget);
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
      'given nobody signed in, when its link is opened, then it names the seller and role and offers the account form',
      (tester) async {
        final api = FakeApi()..on(_read, FakeResponse(200, _openToJoin()));

        await pumpApp(tester, api, at: '/invitations/$_token');

        expect(
          find.text("You're invited to join Olga's Shop on Moneta as Admin."),
          findsOneWidget,
        );
        expect(find.byKey(const Key('create-account')), findsOneWidget);
        expect(find.byKey(const Key('already-have-account')), findsOneWidget);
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
