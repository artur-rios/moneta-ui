import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _page = '/platform/sellers';
const _list = 'GET /api/platform/sellers';

Map<String, Object?> _seller(
  String id,
  String name, {
  String state = 'Active',
  int members = 1,
}) => {
  'id': id,
  'name': name,
  'country': 'BR',
  'state': state,
  'createdAt': DateTime.utc(2026, 11, 2, 12).toIso8601String(),
  'members': members,
};

/// What suspend and reactivate answer: the seller without its team size.
Map<String, Object?> _changed(String id, String name, String state) =>
    _seller(id, name, state: state)..remove('members');

Map<String, Object?> _paged(List<Map<String, Object?>> items) => {
  ...envelope(items),
  'pageNumber': 1,
  'pageSize': 100,
  'totalItems': items.length,
  'totalPages': 1,
  'hasNextPage': false,
};

/// The seller [id]'s row shows its [state] as a status pill and the [rest] of its line.
void _expectRow(String id, String state, String rest) {
  final row = find.byKey(Key('seller-$id'));
  expect(
    find.descendant(
      of: row,
      matching: find.widgetWithText(BifrostStatusPill, state),
    ),
    findsOneWidget,
  );
  expect(find.descendant(of: row, matching: find.text(rest)), findsOneWidget);
}

Future<void> _confirm(WidgetTester tester, String button) async {
  await tester.tap(find.widgetWithText(TextButton, button).first);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, button));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given the platform admin, when the page opens, then each seller shows its state, creation and team size',
    (tester) async {
      final api = FakeApi()
        ..on(
          _list,
          FakeResponse(
            200,
            _paged([
              _seller('a', 'Alpha', members: 3),
              _seller('z', 'Zeta', state: 'Suspended'),
            ]),
          ),
        );

      await pumpApp(tester, api, at: _page, session: testSession());

      expect(find.text('Sellers'), findsWidgets);
      expect(find.text('Alpha'), findsOneWidget);
      _expectRow('a', 'Active', 'Brazil · 3 members · created 11/2/2026');
      _expectRow('z', 'Suspended', 'Brazil · 1 member · created 11/2/2026');
      expect(find.widgetWithText(TextButton, 'Suspend'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Reactivate'), findsOneWidget);
    },
  );

  testWidgets(
    'given an active seller, when the platform admin suspends it and confirms, then it is suspended and the list shows it',
    (tester) async {
      var suspended = false;
      final api = FakeApi()
        ..route(
          _list,
          (_) => FakeResponse(
            200,
            _paged([
              _seller('a', 'Alpha', state: suspended ? 'Suspended' : 'Active'),
            ]),
          ),
        )
        ..route('POST /api/platform/sellers/a/suspend', (_) {
          suspended = true;
          return FakeResponse(
            200,
            envelope(_changed('a', 'Alpha', 'Suspended')),
          );
        });
      await pumpApp(tester, api, at: _page, session: testSession());

      await _confirm(tester, 'Suspend');

      expect(suspended, isTrue);
      expect(find.text('Alpha was suspended.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Reactivate'), findsOneWidget);
    },
  );

  testWidgets(
    'given a suspend dialog, when the platform admin cancels, then nothing is sent',
    (tester) async {
      final api = FakeApi()
        ..on(_list, FakeResponse(200, _paged([_seller('a', 'Alpha')])));
      await pumpApp(tester, api, at: _page, session: testSession());

      await tester.tap(find.widgetWithText(TextButton, 'Suspend'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("Alpha's apps and checkouts will be refused"),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );

  testWidgets(
    'given a suspended seller, when reactivated, then it is active again',
    (tester) async {
      var active = false;
      final api = FakeApi()
        ..route(
          _list,
          (_) => FakeResponse(
            200,
            _paged([
              _seller('z', 'Zeta', state: active ? 'Active' : 'Suspended'),
            ]),
          ),
        )
        ..route('POST /api/platform/sellers/z/reactivate', (_) {
          active = true;
          return FakeResponse(200, envelope(_changed('z', 'Zeta', 'Active')));
        });
      await pumpApp(tester, api, at: _page, session: testSession());

      await _confirm(tester, 'Reactivate');

      expect(find.text('Zeta was reactivated.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Suspend'), findsOneWidget);
    },
  );

  testWidgets(
    'given a seller someone else already suspended, when suspended, then it says so and the list is reloaded',
    (tester) async {
      var reads = 0;
      final api = FakeApi()
        ..route(_list, (_) {
          reads++;
          return FakeResponse(
            200,
            _paged([
              _seller('a', 'Alpha', state: reads > 1 ? 'Suspended' : 'Active'),
            ]),
          );
        })
        ..on(
          'POST /api/platform/sellers/a/suspend',
          FakeResponse(
            409,
            envelope(null, errors: ['This seller is already suspended.']),
          ),
        );
      await pumpApp(tester, api, at: _page, session: testSession());

      await _confirm(tester, 'Suspend');

      expect(find.text('This seller is already suspended.'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Reactivate'), findsOneWidget);
    },
  );

  testWidgets(
    'given the platform admin on the invitations page, when they open the sellers, then the sellers page opens',
    (tester) async {
      final api = FakeApi()
        ..on(
          'GET /api/platform/seller-invitations',
          FakeResponse(200, _paged([])),
        )
        ..on(_list, FakeResponse(200, _paged([])));
      await pumpApp(
        tester,
        api,
        at: '/platform/seller-invitations',
        session: testSession(),
      );

      await tester.tap(find.byKey(const Key('platform-sellers')));
      await tester.pumpAndSettle();

      expect(find.text('No sellers yet.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a member, when the sellers page is opened, then they are sent home',
    (tester) async {
      final api = FakeApi()
        ..on(
          'GET /api/me/sellers',
          FakeResponse(200, envelope({'sellers': <Object?>[]})),
        );
      await pumpApp(
        tester,
        api,
        at: _page,
        session: testSession(role: SessionRole.member),
      );

      expect(find.text('No sellers yet.'), findsNothing);
      expect(
        api.requests.where((r) => r.path == '/api/platform/sellers'),
        isEmpty,
      );
    },
  );
}
