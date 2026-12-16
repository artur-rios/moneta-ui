import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/leave.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../support/fake_api.dart';
import '../support/pump_app.dart';

FakeApi _api() => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(200, envelope({'sellers': <Map<String, Object?>>[]})),
  );

void main() {
  testWidgets(
    'given nobody signed in, when the button of the not-found page is pressed, then the public home page is loaded',
    (tester) async {
      final left = <Uri>[];
      await pumpApp(
        tester,
        _api(),
        at: '/nowhere',
        overrides: [
          leaveProvider.overrideWithValue((address) async => left.add(address)),
        ],
      );

      await tester.tap(find.text('Go to the home page'));
      await tester.pumpAndSettle();

      expect(left, [Uri.base.resolve('/')]);
    },
  );

  testWidgets(
    'given a signed-in member, when the button of the not-found page is pressed, then the app home opens',
    (tester) async {
      await pumpApp(
        tester,
        _api(),
        at: '/nowhere',
        session: testSession(role: SessionRole.member),
      );

      await tester.tap(find.text('Go to the home page'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining("You're not a member of any seller yet"),
        findsOneWidget,
      );
    },
  );
}
