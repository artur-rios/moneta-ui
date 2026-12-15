import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller/history';
const _page = '/sellers/$_seller/history';

Map<String, Object?> _entry({
  required String recordId,
  required String kind,
  String actor = 'i-1',
  String? name = 'Ada Lovelace',
  String? email = 'ada@example.com',
}) => {
  'at': '2026-12-12T10:00:00Z',
  'actor': actor,
  'actorName': name,
  'actorEmail': email,
  'recordKind': kind,
  'recordId': recordId,
  'before': '{"code":"OLD"}',
  'after': '{"code":"NEW"}',
};

FakeApi _fake({List<Map<String, Object?>>? entries, bool more = false}) =>
    FakeApi()
      ..on(
        'GET /api/me/sellers',
        FakeResponse(
          200,
          envelope({
            'sellers': [membership(_seller, 'Alpha', role: 'Viewer')],
          }),
        ),
      )
      ..on(
        'GET $_api',
        FakeResponse(
          200,
          envelope({
            'entries':
                entries ??
                [
                  _entry(recordId: 'r-1', kind: 'Coupon'),
                  _entry(
                    recordId: 'r-2',
                    kind: 'SellerState',
                    actor: 'i-9',
                    name: null,
                    email: null,
                  ),
                ],
            'more': more,
          }),
        ),
      );

Session _member() => testSession(role: SessionRole.member);

void main() {
  testWidgets(
    'given changes, when a Viewer opens the history, then each shows who made it and its values',
    (tester) async {
      await pumpApp(tester, _fake(), at: _page, session: _member());

      expect(find.text('Coupon · Ada Lovelace'), findsOneWidget);
      expect(
        find.text('Seller suspension · Platform admin or former member'),
        findsOneWidget,
      );

      await tester.tap(find.text('Coupon · Ada Lovelace'));
      await tester.pumpAndSettle();

      expect(find.textContaining('"OLD"'), findsOneWidget);
      expect(find.textContaining('"NEW"'), findsOneWidget);
    },
  );

  testWidgets(
    'given the history, when a member filters by kind and member, then the API is asked for them',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('history-kind')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coupon').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('history-member')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ada Lovelace').last);
      await tester.pumpAndSettle();

      final asked = api.requests.where((r) => r.path == _api).last.query;
      expect((asked['kind'], asked['member']), ('Coupon', 'i-1'));
    },
  );

  testWidgets(
    'given nothing matches, when a member opens the history, then it says so',
    (tester) async {
      await pumpApp(
        tester,
        _fake(entries: []),
        at: _page,
        session: _member(),
      );

      expect(find.text('No change matches.'), findsOneWidget);
    },
  );

  testWidgets(
    'given more changes than are listed, when a member opens the history, then it says to narrow the filters',
    (tester) async {
      await pumpApp(tester, _fake(more: true), at: _page, session: _member());

      expect(find.textContaining('Only the 200 newest'), findsOneWidget);
    },
  );

  testWidgets(
    'given the seller home, when a member opens the history, then it shows',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await tester.ensureVisible(find.byKey(const Key('open-history')));
      await tester.tap(find.byKey(const Key('open-history')));
      await tester.pumpAndSettle();

      expect(find.text('Change history'), findsOneWidget);
    },
  );
}
