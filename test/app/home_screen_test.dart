import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/public_home.dart';
import 'package:moneta_ui/shared/leave.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../support/fake_api.dart';
import '../support/pump_app.dart';

FakeApi _api() => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership('s-1', 'Alpha')],
      }),
    ),
  );

void main() {
  testWidgets(
    'given a signed-in member, when / is opened, then the app home lists their sellers',
    (tester) async {
      await pumpApp(
        tester,
        _api(),
        session: testSession(role: SessionRole.member),
      );

      expect(find.text('Your sellers'), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
    },
  );

  testWidgets(
    'given nobody signed in, when /home is opened, then the public home page is loaded once',
    (tester) async {
      final left = <Uri>[];
      await pumpApp(
        tester,
        _api(),
        at: '/home',
        overrides: [
          leaveProvider.overrideWithValue((address) async => left.add(address)),
        ],
      );

      expect(left, [Uri.base.resolve('/')]);
    },
  );

  testWidgets(
    'given nobody signed in, when / is opened in the app, then the public home page is loaded once',
    (tester) async {
      final left = <Uri>[];
      await pumpApp(
        tester,
        _api(),
        overrides: [
          leaveProvider.overrideWithValue((address) async => left.add(address)),
        ],
      );

      expect(left, [Uri.base.resolve('/')]);
    },
  );

  testWidgets(
    'given a signed-in member, when Sign out is pressed, then the session is forgotten and the public home page is loaded',
    (tester) async {
      final left = <Uri>[];
      final store = MemorySessionStore(testSession(role: SessionRole.member));
      await pumpApp(
        tester,
        _api(),
        at: '/home',
        session: store.session,
        store: store,
        overrides: [
          leaveProvider.overrideWithValue((address) async => left.add(address)),
        ],
      );

      await tester.tap(find.byKey(const Key('sign-out')));
      await tester.pumpAndSettle();

      expect(store.session, isNull);
      expect(left, [Uri.base.resolve('/')]);
    },
  );

  testWidgets(
    'given the app itself was loaded at / (no public page is served, as under flutter run), when nobody is signed in, then sign-in opens instead of loading / again',
    (tester) async {
      final left = <Uri>[];
      await pumpApp(
        tester,
        _api(),
        overrides: [
          launchAddressProvider.overrideWithValue(
            Uri.parse('http://localhost:5000/'),
          ),
          leaveProvider.overrideWithValue((address) async => left.add(address)),
        ],
      );

      expect(left, isEmpty);
      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
    },
  );
}
