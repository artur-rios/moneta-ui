import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller/reports';
const _page = '/sellers/$_seller/reports';

Map<String, Object?> _charged({bool empty = false, String by = 'Day'}) => {
  'from': '2026-11-14',
  'to': '2026-12-13',
  'by': by,
  'currencies': empty
      ? <Object?>[]
      : [
          {
            'currency': 'BRL',
            'charged': 3000,
            'refunded': 300,
            'kept': 2700,
            'rows': [
              {
                'period': '2026-12-10',
                'charged': 3000,
                'refunded': 300,
                'kept': 2700,
              },
            ],
          },
        ],
};

Map<String, Object?> _failures({bool empty = false}) => {
  'from': '2026-11-14',
  'to': '2026-12-13',
  'failedPayments': empty
      ? <Object?>[]
      : [
          {
            'paymentId': 'p-1',
            'billId': 'b-1',
            'customerId': 'c-1',
            'customerName': 'Ada Lovelace',
            'customerEmail': 'ada@example.com',
            'currency': 'BRL',
            'amount': 1000,
            'failureKind': 'Decline',
            'createdAt': '2026-12-12T10:00:00Z',
          },
        ],
  'subscriptions': empty
      ? <Object?>[]
      : [
          {
            'subscriptionId': 'sub-1',
            'customerId': 'c-2',
            'customerName': null,
            'customerEmail': 'grace@example.com',
            'productName': 'Pro',
            'state': 'Suspended',
            'currency': 'BRL',
            'currentPeriodEnd': '2026-12-01T10:00:00Z',
            'suspendedAt': '2026-12-11T10:00:00Z',
          },
        ],
};

Map<String, Object?> _due({bool empty = false}) => {
  'from': '2026-12-13',
  'to': '2027-01-11',
  'currencies': empty
      ? <Object?>[]
      : [
          {
            'currency': 'BRL',
            'openBills': 1000,
            'renewals': 2000,
            'total': 3000,
          },
        ],
  'bills': empty
      ? <Object?>[]
      : [
          {
            'billId': 'b-2',
            'customerId': 'c-1',
            'customerName': 'Ada Lovelace',
            'customerEmail': 'ada@example.com',
            'currency': 'BRL',
            'total': 1000,
            'dueAt': '2026-12-20T10:00:00Z',
          },
        ],
  'renewals': empty
      ? <Object?>[]
      : [
          {
            'subscriptionId': 'sub-2',
            'customerId': 'c-3',
            'customerName': 'Bob',
            'customerEmail': 'bob@example.com',
            'productName': 'Pro',
            'currency': 'BRL',
            'amount': 2000,
            'renewsAt': '2026-12-25T10:00:00Z',
          },
        ],
};

FakeApi _fake({bool empty = false}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: 'Viewer')],
      }),
    ),
  )
  ..route(
    'GET $_api/charged',
    (request) => FakeResponse(
      200,
      envelope(_charged(empty: empty, by: request.query['by'] ?? 'Day')),
    ),
  )
  ..on(
    'GET $_api/failures',
    FakeResponse(200, envelope(_failures(empty: empty))),
  )
  ..on('GET $_api/due', FakeResponse(200, envelope(_due(empty: empty))));

Session _member() => testSession(role: SessionRole.member);

void main() {
  testWidgets(
    'given money in, failures and dues, when a Viewer opens the reports, then each shows its figures',
    (tester) async {
      await pumpApp(tester, _fake(), at: _page, session: _member());

      expect(find.text('Reports'), findsOneWidget);
      expect(find.textContaining('Kept R\$'), findsNWidgets(2));
      expect(find.text('Ada Lovelace'), findsNWidgets(2));
      expect(find.textContaining('Declined'), findsOneWidget);
      expect(find.text('grace@example.com'), findsOneWidget);
      expect(find.textContaining('Suspended'), findsOneWidget);
      expect(find.byKey(const Key('report-due-BRL')), findsOneWidget);
      expect(find.textContaining('Renewal of Pro'), findsOneWidget);
    },
  );

  testWidgets(
    'given the reports, when a member groups by month, then the charged report is asked by month',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('report-by-month')));
      await tester.pumpAndSettle();

      expect(
        api.requests
            .where((r) => r.path == '$_api/charged')
            .map((r) => r.query['by']),
        ['Day', 'Month'],
      );
    },
  );

  testWidgets(
    'given nothing in the periods, when a member opens the reports, then they say so instead of failing (AF-03)',
    (tester) async {
      await pumpApp(tester, _fake(empty: true), at: _page, session: _member());

      expect(find.text('Nothing was charged in this period.'), findsOneWidget);
      expect(find.text('No payment failed in this period.'), findsOneWidget);
      expect(
        find.text('No subscription is past due or suspended.'),
        findsOneWidget,
      );
      expect(find.text('Nothing is due in this period.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the seller home, when a member opens the reports, then they show',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await tester.ensureVisible(find.byKey(const Key('open-reports')));
      await tester.tap(find.byKey(const Key('open-reports')));
      await tester.pumpAndSettle();

      expect(find.text('Money in'), findsOneWidget);
    },
  );
}
