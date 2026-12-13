import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/members';
const _members = 'GET /api/sellers/$_seller/members';
const _invite = 'POST /api/sellers/$_seller/member-invitations';

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _person(String name, String email, String role) => {
  'id': 'm-$name',
  'identityId': 'i-$name',
  'name': name,
  'email': email,
  'role': role,
  'joinedAt': testNow.toIso8601String(),
};

Map<String, Object?> _pending(
  String id,
  String email, {
  String role = 'Admin',
}) => {
  'id': id,
  'email': email,
  'role': role,
  'heimdallResult': 'Sent',
  'emailState': 'Sent',
  'createdAt': testNow.toIso8601String(),
  'expiresAt': DateTime.utc(2026, 12, 20, 12).toIso8601String(),
};

Map<String, Object?> _team({
  List<Map<String, Object?>> invitations = const [],
}) => envelope({
  'members': [
    _person('Olga', 'olga@example.com', 'Owner'),
    _person('Vera', 'vera@example.com', 'Viewer'),
  ],
  'invitations': invitations,
});

FakeApi _api({String role = 'Owner', String state = 'Active'}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: role, state: state)],
      }),
    ),
  );

Future<void> _inviteAs(WidgetTester tester, String email, String role) async {
  await tester.enterText(find.byKey(const Key('team-invite-email')), email);
  await tester.tap(find.byKey(const Key('team-invite-role')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(role).last);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('team-invite-send')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given an Owner, when the team opens, then members and open invitations show with their roles',
    (tester) async {
      final api = _api()
        ..on(
          _members,
          FakeResponse(
            200,
            _team(invitations: [_pending('inv-1', 'ada@example.com')]),
          ),
        );

      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('Olga'), findsOneWidget);
      expect(find.text('olga@example.com · Owner'), findsOneWidget);
      expect(find.text('vera@example.com · Viewer'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Admin · Expires 12/20/2026'), findsOneWidget);
      expect(find.byKey(const Key('team-invite-send')), findsOneWidget);
    },
  );

  testWidgets(
    'given an Owner, when they invite an address as Admin, then it is sent and listed',
    (tester) async {
      var sent = false;
      final api = _api()
        ..route(
          _members,
          (_) => FakeResponse(
            200,
            _team(
              invitations: [if (sent) _pending('inv-2', 'ada@example.com')],
            ),
          ),
        )
        ..route(_invite, (_) {
          sent = true;
          return FakeResponse(
            201,
            envelope({
              ..._pending('inv-2', 'ada@example.com'),
              'state': 'Open',
            }),
          );
        });
      await pumpApp(tester, api, at: _page, session: _member());

      await _inviteAs(tester, 'ada@example.com', 'Admin');

      expect(api.requests.firstWhere((r) => r.method == 'POST').body, {
        'email': 'ada@example.com',
        'role': 'Admin',
      });
      expect(find.text('Invitation sent to ada@example.com.'), findsOneWidget);
      expect(find.byKey(const Key('team-invitation-inv-2')), findsOneWidget);
    },
  );

  final refusals = <String, (int, String)>{
    'This address is already a member of the seller.': (
      409,
      'This address is already a member of the seller.',
    ),
    'This address already has an open invitation to the seller.': (
      409,
      'This address already has an open invitation.',
    ),
    'Email is not a valid address.': (400, 'Enter a valid email address.'),
    'Heimdall is unavailable, so the invitation was not sent. Try again later.':
        (503, 'Heimdall is unavailable, so nothing was sent. Try again later.'),
  };
  for (final MapEntry(key: error, value: (status, message))
      in refusals.entries) {
    testWidgets(
      'given the API answers "$error", when an Owner invites, then the page says so',
      (tester) async {
        final api = _api()
          ..on(_members, FakeResponse(200, _team()))
          ..on(_invite, FakeResponse(status, envelope(null, errors: [error])));
        await pumpApp(tester, api, at: _page, session: _member());

        await _inviteAs(tester, 'ada@example.com', 'Viewer');

        expect(find.text(message), findsOneWidget);
      },
    );
  }

  testWidgets(
    'given an Owner, when they revoke an invitation and confirm, then it is revoked and gone',
    (tester) async {
      var revoked = false;
      final api = _api()
        ..route(
          _members,
          (_) => FakeResponse(
            200,
            _team(
              invitations: [if (!revoked) _pending('inv-1', 'ada@example.com')],
            ),
          ),
        )
        ..route('DELETE /api/sellers/$_seller/member-invitations/inv-1', (_) {
          revoked = true;
          return FakeResponse(
            200,
            envelope({
              ..._pending('inv-1', 'ada@example.com'),
              'state': 'Revoked',
            }),
          );
        });
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.widgetWithText(TextButton, 'Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Revoke'));
      await tester.pumpAndSettle();

      expect(revoked, isTrue);
      expect(find.byKey(const Key('team-invitation-inv-1')), findsNothing);
    },
  );

  for (final role in ['Admin', 'Viewer']) {
    testWidgets(
      'given an $role, when the team opens, then they see it but cannot invite or revoke',
      (tester) async {
        final api = _api(role: role)
          ..on(
            _members,
            FakeResponse(
              200,
              _team(invitations: [_pending('inv-1', 'ada@example.com')]),
            ),
          );

        await pumpApp(tester, api, at: _page, session: _member());

        expect(find.text('Olga'), findsOneWidget);
        expect(find.byKey(const Key('team-invite-send')), findsNothing);
        expect(find.widgetWithText(TextButton, 'Revoke'), findsNothing);
      },
    );
  }

  testWidgets(
    'given a suspended seller, when its Owner opens the team, then it is read-only and says why',
    (tester) async {
      final api = _api(state: 'Suspended')
        ..on(_members, FakeResponse(200, _team()));

      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.byKey(const Key('team-invite-send')), findsNothing);
      expect(
        find.text(
          "Moneta's operator suspended this seller. You can see everything, but change nothing until it is reactivated.",
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a seller area, when the member opens the team, then the team page opens',
    (tester) async {
      final api = _api()..on(_members, FakeResponse(200, _team()));
      await pumpApp(tester, api, at: '/sellers/$_seller', session: _member());

      await tester.tap(find.byKey(const Key('open-team')));
      await tester.pumpAndSettle();

      expect(find.text('vera@example.com · Viewer'), findsOneWidget);
    },
  );
}
