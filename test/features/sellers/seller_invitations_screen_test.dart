import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/session/session_controller.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _page = '/platform/seller-invitations';
const _list = 'GET /api/platform/seller-invitations';
const _invite = 'POST /api/platform/seller-invitations';

Map<String, Object?> _invitation(
  String id,
  String email, {
  String state = 'Open',
  String heimdall = 'Sent',
  String? emailState = 'Sent',
}) => {
  'id': id,
  'email': email,
  'state': state,
  'heimdallResult': heimdall,
  'emailState': emailState,
  'createdAt': testNow.toIso8601String(),
  'expiresAt': DateTime.utc(2026, 12, 20, 12).toIso8601String(),
};

Map<String, Object?> _page0(List<Map<String, Object?>> items) => {
  ...envelope(items),
  'pageNumber': 1,
  'pageSize': 100,
  'totalItems': items.length,
  'totalPages': 1,
  'hasNextPage': false,
};

/// The invitation [id]'s row shows its [state] as a status pill and, when there is more to say, the [rest] of its line.
void _expectRow(String id, String state, String? rest) {
  final row = find.byKey(Key('invitation-$id'));
  expect(
    find.descendant(
      of: row,
      matching: find.widgetWithText(BifrostStatusPill, state),
    ),
    findsOneWidget,
  );
  if (rest != null) {
    expect(find.descendant(of: row, matching: find.text(rest)), findsOneWidget);
  }
}

Future<void> _send(WidgetTester tester, String email) async {
  await tester.enterText(find.byKey(const Key('invite-email')), email);
  await tester.tap(find.byKey(const Key('invite-send')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given the platform admin, when the page opens, then each invitation shows its state and email',
    (tester) async {
      final api = FakeApi()
        ..on(
          _list,
          FakeResponse(
            200,
            _page0([
              _invitation('a', 'open@example.com', emailState: 'Pending'),
              _invitation(
                'b',
                'known@example.com',
                heimdall: 'AlreadyRegistered',
              ),
              _invitation('c', 'used@example.com', state: 'Accepted'),
              _invitation(
                'd',
                'lost@example.com',
                state: 'Expired',
                emailState: 'GivenUp',
              ),
            ]),
          ),
        );

      await pumpApp(tester, api, at: _page, session: testSession());

      _expectRow('a', 'Open', 'Expires 12/20/2026 · Email not sent yet');
      _expectRow('b', 'Open', 'Expires 12/20/2026 · Already has an account');
      _expectRow('c', 'Used', null);
      expect(find.text('Used'), findsOneWidget);
      _expectRow('d', 'Expired', 'Email could not be sent');
      expect(find.text('Revoke'), findsNWidgets(2));
      expect(api.requests.single.headers['Authorization'], 'Bearer token-1');
    },
  );

  testWidgets('given no invitations, when the page opens, then it says so', (
    tester,
  ) async {
    final api = FakeApi()..on(_list, FakeResponse(200, _page0([])));

    await pumpApp(tester, api, at: _page, session: testSession());

    expect(find.text('No seller invitations yet.'), findsOneWidget);
  });

  testWidgets(
    'given a member, when the page is opened, then they are sent home',
    (tester) async {
      await pumpApp(
        tester,
        FakeApi(),
        at: _page,
        session: testSession(role: SessionRole.member),
      );

      expect(find.text('Payments for small sellers'), findsOneWidget);
    },
  );

  testWidgets(
    'given an address, when the invitation is sent, then it is listed and confirmed',
    (tester) async {
      var items = <Map<String, Object?>>[];
      final api = FakeApi()
        ..route(_list, (_) => FakeResponse(200, _page0(items)))
        ..route(_invite, (_) {
          items = [_invitation('a', 'new@example.com')];
          return FakeResponse(201, envelope(null));
        });
      await pumpApp(tester, api, at: _page, session: testSession());

      await _send(tester, ' new@example.com ');

      expect(api.requests.firstWhere((r) => r.method == 'POST').body, {
        'email': 'new@example.com',
      });
      expect(find.text('Invitation sent to new@example.com.'), findsOneWidget);
      expect(find.text('new@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'given an address with an open invitation, when it is revoked and sent again, then the old one goes first',
    (tester) async {
      var open = true;
      const duplicate = 'This address already has an open seller invitation.';
      final api = FakeApi()
        ..route(
          _list,
          (_) => FakeResponse(
            200,
            _page0(open ? [_invitation('a', 'dup@example.com')] : []),
          ),
        )
        ..route(
          _invite,
          (_) => open
              ? FakeResponse(409, envelope(null, errors: [duplicate]))
              : FakeResponse(201, envelope(null)),
        )
        ..route('DELETE /api/platform/seller-invitations/a', (_) {
          open = false;
          return FakeResponse(200, envelope(null));
        });
      await pumpApp(tester, api, at: _page, session: testSession());

      await _send(tester, 'dup@example.com');
      expect(find.text('Invitation already open'), findsOneWidget);
      await tester.tap(find.text('Revoke and send again'));
      await tester.pumpAndSettle();

      final calls = [for (final r in api.requests) '${r.method} ${r.path}'];
      expect(calls.where((c) => c.startsWith('DELETE')), [
        'DELETE /api/platform/seller-invitations/a',
      ]);
      expect(
        calls.lastIndexOf(_invite),
        greaterThan(calls.indexOf('DELETE /api/platform/seller-invitations/a')),
      );
      expect(find.text('Invitation sent to dup@example.com.'), findsOneWidget);
    },
  );

  testWidgets(
    'given an address with an open invitation, when the admin cancels, then nothing more is sent',
    (tester) async {
      final api = FakeApi()
        ..on(
          _list,
          FakeResponse(200, _page0([_invitation('a', 'dup@example.com')])),
        )
        ..on(
          _invite,
          FakeResponse(
            409,
            envelope(
              null,
              errors: ['This address already has an open seller invitation.'],
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: testSession());

      await _send(tester, 'dup@example.com');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method != 'GET'), hasLength(1));
    },
  );

  final failures = <(int, List<String>), String>{
    (400, ['Email is not a valid address.']): 'Enter a valid email address.',
    (
      503,
      [
        'Heimdall is unavailable, so the invitation was not sent. Try again later.',
      ],
    ): 'Heimdall is unavailable, so nothing was sent. Try again later.',
    (
      503,
      [
        "Heimdall refused the invitation: allow Moneta's application to send registration invitations in Heimdall, "
            "and keep Moneta's scope invite-only.",
      ],
    ): "Heimdall refused the invitation. In Heimdall, allow Moneta's application to send registration invitations, "
        "and keep Moneta's scope invite-only.",
    (500, []): 'Moneta is unavailable right now. Try again later.',
  };
  for (final MapEntry(key: (status, errors), value: message)
      in failures.entries) {
    testWidgets(
      'given the API answers $status ${errors.join()}, when an invitation is sent, then the page says why',
      (tester) async {
        final api = FakeApi()
          ..on(_list, FakeResponse(200, _page0([])))
          ..on(_invite, FakeResponse(status, envelope(null, errors: errors)));
        await pumpApp(tester, api, at: _page, session: testSession());

        await _send(tester, 'x@example.com');

        expect(find.text(message), findsOneWidget);
      },
    );
  }

  testWidgets('given an empty address, when sending, then nothing is sent', (
    tester,
  ) async {
    final api = FakeApi()..on(_list, FakeResponse(200, _page0([])));
    await pumpApp(tester, api, at: _page, session: testSession());

    await tester.tap(find.byKey(const Key('invite-send')));
    await tester.pumpAndSettle();

    expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets(
    'given an open invitation, when it is revoked, then it is confirmed',
    (tester) async {
      final api = FakeApi()
        ..on(
          _list,
          FakeResponse(200, _page0([_invitation('a', 'open@example.com')])),
        )
        ..on(
          'DELETE /api/platform/seller-invitations/a',
          FakeResponse(200, envelope(null)),
        );
      await pumpApp(tester, api, at: _page, session: testSession());

      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      expect(
        find.text('The link sent to open@example.com stops working at once.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Revoke').last);
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'DELETE'), hasLength(1));
      expect(find.text('Invitation revoked.'), findsOneWidget);
    },
  );

  testWidgets(
    'given an invitation used meanwhile, when it is revoked, then the page says it was used',
    (tester) async {
      final api = FakeApi()
        ..on(
          _list,
          FakeResponse(200, _page0([_invitation('a', 'open@example.com')])),
        )
        ..on(
          'DELETE /api/platform/seller-invitations/a',
          FakeResponse(
            409,
            envelope(null, errors: ['This invitation was already used.']),
          ),
        );
      await pumpApp(tester, api, at: _page, session: testSession());

      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Revoke').last);
      await tester.pumpAndSettle();

      expect(find.text('This invitation was already used.'), findsOneWidget);
    },
  );

  testWidgets('given the list fails, when retried, then it loads', (
    tester,
  ) async {
    var fail = true;
    final api = FakeApi()
      ..route(
        _list,
        (_) => fail ? const FakeResponse(503) : FakeResponse(200, _page0([])),
      );
    await pumpApp(tester, api, at: _page, session: testSession());
    expect(find.text('The invitations could not be loaded.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('No seller invitations yet.'), findsOneWidget);
  });

  testWidgets(
    'given the token was refused, when the list loads, then the admin is asked to sign in again',
    (tester) async {
      final api = FakeApi()..on(_list, const FakeResponse(401));
      final container = await pumpApp(
        tester,
        api,
        at: _page,
        session: testSession(),
      );

      expect(container.read(sessionProvider), isNull);
      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the platform admin, when they sign out, then the sign-in page returns',
    (tester) async {
      final api = FakeApi()..on(_list, FakeResponse(200, _page0([])));
      final container = await pumpApp(
        tester,
        api,
        at: _page,
        session: testSession(),
      );

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(container.read(sessionProvider), isNull);
      expect(
        find.text('Sign in with your email and password.'),
        findsOneWidget,
      );
    },
  );
}
