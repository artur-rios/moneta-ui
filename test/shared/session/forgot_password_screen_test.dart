import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _recovery = 'POST /api/auth/password-recovery';
const _sent =
    'If the address has an account, a link to reset its password is on its way.';

Future<void> _send(WidgetTester tester, String email) async {
  await tester.enterText(find.byKey(const Key('recovery-email')), email);
  await tester.tap(find.byKey(const Key('send-reset-link')));
  await tester.pumpAndSettle();
}

void main() {
  for (final known in [true, false]) {
    testWidgets(
      'given the recovery page, when sending an ${known ? 'address with an account' : 'unknown address'}, then the same confirmation shows whatever the answer',
      (tester) async {
        final api = FakeApi()
          ..on(_recovery, FakeResponse(202, envelope(null, messages: [_sent])));
        await pumpApp(tester, api, at: '/forgot-password');

        await _send(tester, known ? ' ada@example.com ' : 'nobody@example.com');

        expect(find.text(_sent), findsOneWidget);
        expect(api.requests.single.body, {
          'email': known ? 'ada@example.com' : 'nobody@example.com',
        });
      },
    );
  }

  testWidgets(
    'given the API unavailable, when sending an address, then it says to try later',
    (tester) async {
      final api = FakeApi()..on(_recovery, FakeResponse(503, envelope(null)));
      await pumpApp(tester, api, at: '/forgot-password');

      await _send(tester, 'ada@example.com');

      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
      expect(find.text(_sent), findsNothing);
    },
  );

  testWidgets(
    'given an empty address, when sending, then it is required and nothing is called',
    (tester) async {
      final api = FakeApi();
      await pumpApp(tester, api, at: '/forgot-password');

      await _send(tester, ' ');

      expect(find.text('Required'), findsOneWidget);
      expect(api.requests, isEmpty);
    },
  );
}
