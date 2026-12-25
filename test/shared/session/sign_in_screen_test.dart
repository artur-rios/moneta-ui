import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/session/session_controller.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

Map<String, Object?> _signedIn(String role) => envelope({
  'token': 'token-9',
  'expiresAt': testNow.add(const Duration(hours: 1)).toIso8601String(),
  'role': role,
  'requiresTwoFactor': false,
});

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('sign-in-email')),
    ' ana@example.com ',
  );
  await tester.enterText(find.byKey(const Key('sign-in-password')), 'secret');
  await tester.tap(find.byKey(const Key('sign-in-submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given a desktop window, when the sign-in shows, then its fields and its button span the panel, as far from either edge',
    (tester) async {
      await pumpApp(
        tester,
        FakeApi(),
        at: '/sign-in',
        size: const Size(1440, 900),
      );

      final panel = tester.getRect(find.byType(BifrostPanel));
      const inset = BifrostSizes.pageInsetExpanded;
      final field = tester.getRect(find.byKey(const Key('sign-in-email')));
      final submit = tester.getRect(find.byKey(const Key('sign-in-submit')));
      expect(field.left, panel.left + inset);
      expect(field.right, panel.right - inset);
      expect(submit.left, field.left);
      expect(submit.right, field.right);
    },
  );

  testWidgets(
    'given nobody signed in, when a platform page is opened, then the sign-in page asks first',
    (tester) async {
      await pumpApp(tester, FakeApi(), at: '/platform/seller-invitations');

      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the platform admin, when they sign in, then the session is kept and the invitations open',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/auth/sign-in',
          FakeResponse(200, _signedIn('PlatformAdmin')),
        )
        ..on(
          'GET /api/platform/seller-invitations',
          FakeResponse(200, envelope(<Object?>[])),
        );
      final store = MemorySessionStore();
      final container = await pumpApp(
        tester,
        api,
        at: '/sign-in?from=%2Fplatform%2Fseller-invitations',
        store: store,
      );

      await _signIn(tester);

      expect(api.requests.first.body, {
        'email': 'ana@example.com',
        'password': 'secret',
      });
      expect(container.read(sessionProvider)?.role, SessionRole.platformAdmin);
      expect(store.session?.token, 'token-9');
      expect(
        find.text(
          'Invite a person to create a seller and become its first Owner. The link works for 7 days.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a member, when they sign in, then they land on the home page',
    (tester) async {
      final api = FakeApi()
        ..on('POST /api/auth/sign-in', FakeResponse(200, _signedIn('Member')));
      await pumpApp(tester, api, at: '/sign-in');

      await _signIn(tester);

      expect(find.text('Payments for small sellers'), findsOneWidget);
    },
  );

  testWidgets(
    'given two-step verification, when the code is entered, then the challenge is answered and the session starts',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/auth/sign-in',
          FakeResponse(
            200,
            envelope({
              'requiresTwoFactor': true,
              'challengeToken': 'challenge-1',
              'availableMethods': ['Totp', 'Email'],
            }),
          ),
        )
        ..on(
          'POST /api/auth/two-factor/resend',
          FakeResponse(200, envelope(<String, Object?>{})),
        )
        ..on(
          'POST /api/auth/two-factor/verify',
          FakeResponse(200, _signedIn('Member')),
        );
      final container = await pumpApp(tester, api, at: '/sign-in');

      await _signIn(tester);
      expect(find.text('Two-step verification'), findsOneWidget);

      await tester.tap(find.text('Send the code again'));
      await tester.pumpAndSettle();
      expect(
        find.text('If the code was emailed, a new one is on its way.'),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(const Key('sign-in-code')), '123456');
      await tester.tap(find.byKey(const Key('sign-in-submit')));
      await tester.pumpAndSettle();

      expect(api.requests.lastWhere((r) => r.path.endsWith('/verify')).body, {
        'challengeToken': 'challenge-1',
        'code': '123456',
      });
      expect(container.read(sessionProvider)?.token, 'token-9');
    },
  );

  testWidgets(
    'given a recovery code, when it is entered, then it is sent as one',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/auth/sign-in',
          FakeResponse(
            200,
            envelope({
              'requiresTwoFactor': true,
              'challengeToken': 'challenge-1',
              'availableMethods': ['Totp'],
            }),
          ),
        )
        ..on(
          'POST /api/auth/two-factor/verify',
          FakeResponse(401, envelope(null, errors: ['Rejected.'])),
        );
      await pumpApp(tester, api, at: '/sign-in');
      await _signIn(tester);
      expect(find.text('Send the code again'), findsNothing);

      await tester.tap(find.text('Use a recovery code'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('sign-in-code')),
        'abcd-efgh',
      );
      await tester.tap(find.byKey(const Key('sign-in-submit')));
      await tester.pumpAndSettle();

      expect(api.requests.lastWhere((r) => r.path.endsWith('/verify')).body, {
        'challengeToken': 'challenge-1',
        'recoveryCode': 'abcd-efgh',
      });
      expect(
        find.text(
          'The code is incorrect or was already used, or the verification expired.',
        ),
        findsOneWidget,
      );
    },
  );

  final refusals = <int, (List<String>, String)>{
    401: (['Invalid credentials.'], 'The email or password is incorrect.'),
    429: ([], 'Too many attempts. Try again in a few minutes.'),
    503: ([], 'Sign-in is unavailable right now. Try again later.'),
    400: ([], 'Fill in every field.'),
  };
  for (final MapEntry(key: status, value: (errors, message))
      in refusals.entries) {
    testWidgets(
      'given the API answers $status, when signing in, then the page says why',
      (tester) async {
        final api = FakeApi()
          ..on(
            'POST /api/auth/sign-in',
            FakeResponse(status, envelope(null, errors: errors)),
          );
        await pumpApp(tester, api, at: '/sign-in');

        await _signIn(tester);

        expect(find.text(message), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given an account Moneta does not serve, when signing in, then the page says it has no access',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/auth/sign-in',
          FakeResponse(
            403,
            envelope(null, errors: ['This account has no access to Moneta.']),
          ),
        );
      await pumpApp(tester, api, at: '/sign-in');

      await _signIn(tester);

      expect(find.byKey(const Key('sign-in-problem')), findsOneWidget);
      expect(
        find.text('This account has no access to Moneta.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a restricted account, when signing in, then the page says Moneta cannot be used',
    (tester) async {
      final api = FakeApi()
        ..on(
          'POST /api/auth/sign-in',
          FakeResponse(
            403,
            envelope(null, errors: ['Processing is restricted.']),
          ),
        );
      await pumpApp(tester, api, at: '/sign-in');

      await _signIn(tester);

      expect(
        find.textContaining('data processing is restricted'),
        findsOneWidget,
      );
    },
  );

  testWidgets('given empty fields, when signing in, then nothing is sent', (
    tester,
  ) async {
    final api = FakeApi();
    await pumpApp(tester, api, at: '/sign-in');

    await tester.tap(find.byKey(const Key('sign-in-submit')));
    await tester.pumpAndSettle();

    expect(api.requests, isEmpty);
    expect(find.text('Required'), findsNWidgets(2));
  });

  testWidgets(
    'given a Brazilian browser, when the sign-in page opens, then it speaks Portuguese',
    (tester) async {
      await pumpApp(
        tester,
        FakeApi(),
        at: '/sign-in',
        locale: const Locale('pt', 'BR'),
      );

      expect(find.text('Entre com seu email e sua senha.'), findsOneWidget);
    },
  );

  testWidgets(
    'given sign-in, when tapping forgot your password, then the recovery page opens',
    (tester) async {
      await pumpApp(tester, FakeApi(), at: '/sign-in');

      await tester.tap(find.byKey(const Key('forgot-password')));
      await tester.pumpAndSettle();

      expect(find.text('Reset your password'), findsOneWidget);
      expect(find.byKey(const Key('recovery-email')), findsOneWidget);
    },
  );
}
