import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/catalogue';
const _api = '/api/sellers/$_seller';

Map<String, Object?> _price(
  String id, {
  String productId = 'p-1',
  int? brl = 4990,
  int? usd,
  String? interval = 'Monthly',
  int? trialDays,
  bool perSeat = false,
  String? usedAt,
  String? archivedAt,
}) => {
  'id': id,
  'productId': productId,
  'amountBrl': brl,
  'amountUsd': usd,
  'interval': interval,
  'trialDays': trialDays,
  'perSeat': perSeat,
  'usedAt': usedAt,
  'archivedAt': archivedAt,
};

FakeApi _fake({
  String role = 'Admin',
  List<Map<String, Object?>>? prices,
  String? planArchivedAt,
}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: role)],
      }),
    ),
  )
  ..on(
    'GET $_api/products',
    FakeResponse(
      200,
      envelope({
        'products': [
          {
            'id': 'p-1',
            'name': 'Pro plan',
            'description': null,
            'kind': 'Plan',
            'archivedAt': planArchivedAt,
            'prices': prices ?? [],
          },
          {
            'id': 'p-2',
            'name': 'Ebook',
            'description': null,
            'kind': 'OneOff',
            'archivedAt': null,
            'prices': <Object?>[],
          },
        ],
      }),
    ),
  );

Session _member() => testSession(role: SessionRole.member);

Future<void> _fillAmounts(
  WidgetTester tester, {
  String? brl,
  String? usd,
}) async {
  if (brl != null) {
    await tester.enterText(find.byKey(const Key('price-brl')), brl);
  }
  if (usd != null) {
    await tester.enterText(find.byKey(const Key('price-usd')), usd);
  }
}

void main() {
  testWidgets(
    'given a plan with prices, when a member opens the catalogue, then each price shows its amounts and terms',
    (tester) async {
      await pumpApp(
        tester,
        _fake(
          prices: [
            _price('pr-1', usd: 999, trialDays: 14, perSeat: true),
            _price(
              'pr-2',
              brl: 49900,
              interval: 'Yearly',
              archivedAt: '2026-12-01T00:00:00Z',
            ),
          ],
        ),
        at: _page,
        session: _member(),
      );

      expect(
        find.textContaining(
          'R\$49.90 / \$9.99 · Monthly · 14-day trial · per seat',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('R\$499.00 · Yearly · Archived'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('archive-price-pr-1')), findsOneWidget);
      expect(find.byKey(const Key('archive-price-pr-2')), findsNothing);
    },
  );

  testWidgets(
    'given a plan, when an Admin adds a yearly price in both currencies with a trial per seat, then it is sent in minor units',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/products/p-1/prices',
          FakeResponse(201, envelope(_price('pr-3'))),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('add-price-p-1')));
      await tester.pumpAndSettle();
      await _fillAmounts(tester, brl: '49,90', usd: '9.99');
      await tester.tap(find.byKey(const Key('price-interval-Yearly')));
      await tester.enterText(find.byKey(const Key('price-trial')), '14');
      await tester.tap(find.byKey(const Key('price-per-seat')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('price-save')));
      await tester.pumpAndSettle();

      final post = api.requests.singleWhere((r) => r.method == 'POST');
      final body = post.body! as Map<String, Object?>;
      expect(
        [
          body['amountBrl'],
          body['amountUsd'],
          body['interval'],
          body['trialDays'],
          body['perSeat'],
        ],
        [4990, 999, 'Yearly', 14, true],
      );
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/products',
        ),
        hasLength(2),
      );
      expect(find.byKey(const Key('price-save')), findsNothing);
    },
  );

  testWidgets(
    'given a one-off product, when an Admin adds a price, then the form asks only for amounts',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/products/p-2/prices',
          FakeResponse(
            201,
            envelope(_price('pr-4', productId: 'p-2', interval: null)),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('add-price-p-2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('price-interval-Monthly')), findsNothing);
      expect(find.byKey(const Key('price-trial')), findsNothing);
      expect(find.byKey(const Key('price-per-seat')), findsNothing);
      await _fillAmounts(tester, usd: '15');
      await tester.tap(find.byKey(const Key('price-save')));
      await tester.pumpAndSettle();

      final body =
          api.requests.singleWhere((r) => r.method == 'POST').body!
              as Map<String, Object?>;
      expect(
        [
          body['amountBrl'],
          body['amountUsd'],
          body['interval'],
          body['perSeat'],
        ],
        [null, 1500, null, false],
      );
    },
  );

  testWidgets(
    'given an amount that is not money, when an Admin saves the price, then the form says so and sends nothing',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('add-price-p-1')));
      await tester.pumpAndSettle();
      await _fillAmounts(tester, brl: 'abc');
      await tester.tap(find.byKey(const Key('price-save')));
      await tester.pumpAndSettle();

      expect(find.text('Enter an amount like 49.90.'), findsOneWidget);
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );

  testWidgets(
    'given a price a checkout used, when an Admin changes it, then they are offered a new price and the old one is archived',
    (tester) async {
      final api =
          _fake(prices: [_price('pr-1', usedAt: '2026-12-10T00:00:00Z')])
            ..on(
              'PUT $_api/prices/pr-1',
              FakeResponse(
                409,
                envelope(
                  null,
                  errors: [
                    'A checkout has used this price, so it cannot change. Create a new price and archive this one.',
                  ],
                ),
              ),
            )
            ..on(
              'POST $_api/products/p-1/prices',
              FakeResponse(201, envelope(_price('pr-5', brl: 5990))),
            )
            ..on(
              'POST $_api/prices/pr-1/archive',
              FakeResponse(
                200,
                envelope(_price('pr-1', archivedAt: '2026-12-13T00:00:00Z')),
              ),
            );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('edit-price-pr-1')));
      await tester.pumpAndSettle();
      await _fillAmounts(tester, brl: '59.90');
      await tester.tap(find.byKey(const Key('price-save')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'A checkout has used this price, so its terms cannot change.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('price-replace')));
      await tester.pumpAndSettle();

      final posts = api.requests.where((r) => r.method == 'POST').toList();
      expect(posts.map((r) => r.path), [
        '$_api/products/p-1/prices',
        '$_api/prices/pr-1/archive',
      ]);
      expect((posts.first.body! as Map<String, Object?>)['amountBrl'], 5990);
      expect(find.byKey(const Key('price-save')), findsNothing);
    },
  );

  testWidgets(
    'given a price, when an Admin archives it and confirms, then it is archived',
    (tester) async {
      final api = _fake(prices: [_price('pr-1')])
        ..on(
          'POST $_api/prices/pr-1/archive',
          FakeResponse(
            200,
            envelope(_price('pr-1', archivedAt: '2026-12-13T00:00:00Z')),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('archive-price-pr-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('archive-confirm')));
      await tester.pumpAndSettle();

      expect(
        api.requests.where((r) => r.path == '$_api/prices/pr-1/archive'),
        hasLength(1),
      );
      expect(find.text('Price archived.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a Viewer or an archived product, when the catalogue shows, then no price can be added there',
    (tester) async {
      await pumpApp(
        tester,
        _fake(role: 'Viewer', prices: [_price('pr-1')]),
        at: _page,
        session: _member(),
      );
      expect(find.byKey(const Key('add-price-p-1')), findsNothing);
      expect(find.byKey(const Key('edit-price-pr-1')), findsNothing);

      await pumpApp(
        tester,
        _fake(planArchivedAt: '2026-12-01T00:00:00Z'),
        at: _page,
        session: _member(),
      );
      expect(find.byKey(const Key('add-price-p-1')), findsNothing);
      expect(find.byKey(const Key('add-price-p-2')), findsOneWidget);
    },
  );
}
