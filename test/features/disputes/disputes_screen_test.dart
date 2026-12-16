import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/leave.dart';
import 'package:moneta_ui/shared/money.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller/disputes';
const _page = '/sellers/$_seller/disputes';
final _amount = formatMoney(4990, 'BRL', 'en');

Map<String, Object?> _dispute({
  required String id,
  String state = 'Open',
  String? email = 'ada@example.com',
  String? url = 'https://dashboard.stripe.com/disputes/du_1',
  String? answerBy,
}) => {
  'id': id,
  'paymentId': 'p-$id',
  'billId': 'b-$id',
  'customerEmail': email,
  'customerName': email == null ? null : 'Ada',
  'amount': 4990,
  'currency': 'BRL',
  'reason': null,
  'answerBy': answerBy,
  'state': state,
  'companyUrl': url,
  'openedAt': '2026-12-12T10:00:00Z',
  'closedAt': state == 'Open' ? null : '2026-12-14T10:00:00Z',
};

FakeApi _fake({List<Map<String, Object?>>? disputes, bool more = false}) =>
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
            'disputes':
                disputes ??
                [
                  _dispute(id: 'd-1', answerBy: '2026-12-30T00:00:00Z'),
                  _dispute(id: 'd-2', email: null, url: null),
                  _dispute(id: 'd-3', state: 'Lost', email: 'bob@example.com'),
                ],
            'more': more,
          }),
        ),
      );

Session _member() => testSession(role: SessionRole.member);

void main() {
  testWidgets(
    'given disputes, when a Viewer opens them, then each shows who, how much, its state and where to answer it',
    (tester) async {
      final opened = <Uri>[];
      await pumpApp(
        tester,
        _fake(),
        at: _page,
        session: _member(),
        overrides: [
          openExternalProvider.overrideWithValue(
            (address) async => opened.add(address),
          ),
        ],
      );

      expect(find.text('ada@example.com · $_amount'), findsOneWidget);
      expect(find.text('Customer · $_amount'), findsOneWidget);
      expect(find.text('Awaiting answer'), findsNWidgets(2));
      expect(find.text('Lost'), findsOneWidget);
      expect(find.byKey(const Key('dispute-answer-d-3')), findsNothing);
      expect(find.textContaining('Answer by'), findsOneWidget);
      expect(
        find.text("Answer it in your payment company's dashboard."),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('dispute-answer-d-1')));
      await tester.pumpAndSettle();

      expect(opened, [Uri.parse('https://dashboard.stripe.com/disputes/du_1')]);
    },
  );

  testWidgets('given no disputes, when opened, then it says none was made', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _fake(disputes: const []),
      at: _page,
      session: _member(),
    );

    expect(find.text('No payment was disputed.'), findsOneWidget);
  });

  testWidgets('given more than the list holds, when opened, then it says so', (
    tester,
  ) async {
    await pumpApp(tester, _fake(more: true), at: _page, session: _member());

    expect(find.text('Only the first 200 disputes are shown.'), findsOneWidget);
  });

  testWidgets(
    'given the seller home, when a member opens disputes, then the disputes page shows',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await tester.tap(find.byKey(const Key('open-disputes')));
      await tester.pumpAndSettle();

      expect(find.text('Disputes'), findsWidgets);
      expect(find.text('ada@example.com · $_amount'), findsOneWidget);
    },
  );
}
