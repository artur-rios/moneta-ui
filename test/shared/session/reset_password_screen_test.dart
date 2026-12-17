import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _reset = 'POST /api/auth/password-reset';

Future<void> _set(
  WidgetTester tester, {
  String password = 'a-new-password',
  String? confirm,
}) async {
  await tester.enterText(find.byKey(const Key('reset-password')), password);
  await tester.enterText(
    find.byKey(const Key('reset-confirm')),
    confirm ?? password,
  );
  await tester.tap(find.byKey(const Key('set-password')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given /reset-password?token=t, when setting a valid password, then sign-in opens with a success message',
    (tester) async {
      final api = FakeApi()
        ..on(
          _reset,
          FakeResponse(
            200,
            envelope(
              null,
              messages: ['Your password is set. Sign in with it.'],
            ),
          ),
        );
      await pumpApp(tester, api, at: '/reset-password?token=t');

      await _set(tester);

      expect(api.requests.single.body, {
        'token': 't',
        'password': 'a-new-password',
      });
      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
      expect(
        find.text('Your password is set. Sign in with it.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given /reset-password without a token, then it says the link is incomplete and offers recovery',
    (tester) async {
      await pumpApp(tester, FakeApi(), at: '/reset-password');

      expect(
        find.text('This link is incomplete. Ask for a new one.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('reset-password')), findsNothing);
      await tester.tap(find.byKey(const Key('ask-new-reset-link')));
      await tester.pumpAndSettle();
      expect(find.text('Reset your password'), findsOneWidget);
    },
  );

  for (final error in [
    'Invalid token.',
    'Token expired.',
    'Token already used.',
  ]) {
    testWidgets(
      'given the API answers "$error", when setting a password, then it says to ask for a new link',
      (tester) async {
        final api = FakeApi()
          ..on(_reset, FakeResponse(400, envelope(null, errors: [error])));
        await pumpApp(tester, api, at: '/reset-password?token=t');

        await _set(tester);

        expect(
          find.text(
            'This link is invalid, has expired or was already used. Ask for a new one.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('ask-new-reset-link')), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given a password the API refuses in Portuguese, when setting it, then the translated message shows under the password',
    (tester) async {
      final api = FakeApi()
        ..on(
          _reset,
          FakeResponse(
            400,
            envelope(null, errors: ['Password must be at least 8 characters.']),
          ),
        );
      await pumpApp(
        tester,
        api,
        at: '/reset-password?token=t',
        locale: const Locale('pt', 'BR'),
      );

      await _set(tester, password: 'short');

      expect(
        find.descendant(
          of: find.byKey(const Key('reset-password')),
          matching: find.text('A senha deve ter pelo menos 8 caracteres.'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a password the API refuses, when setting it, then its message shows under the password',
    (tester) async {
      final api = FakeApi()
        ..on(
          _reset,
          FakeResponse(
            400,
            envelope(null, errors: ['Password must be at least 8 characters.']),
          ),
        );
      await pumpApp(tester, api, at: '/reset-password?token=t');

      await _set(tester, password: 'short');

      expect(
        find.descendant(
          of: find.byKey(const Key('reset-password')),
          matching: find.text('Password must be at least 8 characters.'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the reset page, when the passwords differ, then it says so and calls nothing',
    (tester) async {
      final api = FakeApi();
      await pumpApp(tester, api, at: '/reset-password?token=t');

      await _set(tester, confirm: 'something-else');

      expect(find.text('The passwords do not match.'), findsOneWidget);
      expect(api.requests, isEmpty);
    },
  );
}
