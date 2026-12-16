import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/coupons';
const _api = '/api/sellers/$_seller';

Map<String, Object?> _coupon(
  String id,
  String code, {
  num? percentOff = 10,
  int? amountOff,
  String? currency,
  String duration = 'Once',
  int? periods,
  int? maxUses,
  int uses = 0,
  List<String> products = const [],
  String? archivedAt,
}) => {
  'id': id,
  'code': code,
  'percentOff': percentOff,
  'amountOff': amountOff,
  'currency': currency,
  'duration': duration,
  'durationPeriods': periods,
  'expiresAt': null,
  'maxUses': maxUses,
  'uses': uses,
  'archivedAt': archivedAt,
  'products': products,
};

FakeApi _fake({String role = 'Admin', List<Map<String, Object?>>? coupons}) =>
    FakeApi()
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
                'archivedAt': null,
                'prices': <Object?>[],
              },
            ],
          }),
        ),
      )
      ..on(
        'GET $_api/coupons',
        FakeResponse(
          200,
          envelope({
            'coupons':
                coupons ??
                [
                  _coupon('c-1', 'SAVE10', uses: 3),
                  _coupon(
                    'c-2',
                    'LAUNCH',
                    percentOff: null,
                    amountOff: 1000,
                    currency: 'BRL',
                    duration: 'Repeating',
                    periods: 3,
                    maxUses: 100,
                    uses: 5,
                    products: ['p-1'],
                    archivedAt: '2026-12-01T00:00:00Z',
                  ),
                ],
          }),
        ),
      );

Session _member() => testSession(role: SessionRole.member);

Future<void> _openForm(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('new-coupon')));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('coupon-save')));
  await tester.tap(find.byKey(const Key('coupon-save')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given coupons, when a member opens the coupons page, then each shows its discount, duration, products and uses',
    (tester) async {
      await pumpApp(tester, _fake(), at: _page, session: _member());

      expect(find.text('Coupons'), findsOneWidget);
      expect(find.text('SAVE10'), findsOneWidget);
      expect(
        find.text('10% off · once · all products · 3 uses'),
        findsOneWidget,
      );
      expect(
        find.text(
          'R\$10.00 off · for 3 periods · Pro plan · 5 of 100 uses · Archived',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('archive-coupon-c-1')), findsOneWidget);
      expect(find.byKey(const Key('archive-coupon-c-2')), findsNothing);
    },
  );

  testWidgets(
    'given an Admin, when they create a repeating percentage coupon for a product, then it is sent and the list read again',
    (tester) async {
      final api = _fake(coupons: [])
        ..on(
          'POST $_api/coupons',
          FakeResponse(201, envelope({'coupon': _coupon('c-3', 'LAUNCH')})),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('No coupons yet.'), findsOneWidget);
      await _openForm(tester);
      await tester.enterText(find.byKey(const Key('coupon-code')), 'LAUNCH');
      await tester.enterText(find.byKey(const Key('coupon-percent')), '12,5');
      await _tap(tester, 'coupon-duration-Repeating');
      await tester.enterText(find.byKey(const Key('coupon-periods')), '3');
      await tester.enterText(find.byKey(const Key('coupon-max-uses')), '100');
      await _tap(tester, 'coupon-product-p-1');
      await _save(tester);

      final body =
          api.requests.singleWhere((r) => r.method == 'POST').body!
              as Map<String, Object?>;
      expect(
        [
          body['code'],
          body['percentOff'],
          body['amountOff'],
          body['currency'],
          body['duration'],
          body['durationPeriods'],
          body['maxUses'],
          body['products'],
        ],
        [
          'LAUNCH',
          12.5,
          null,
          null,
          'Repeating',
          3,
          100,
          ['p-1'],
        ],
      );
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/coupons',
        ),
        hasLength(2),
      );
      expect(find.byKey(const Key('coupon-save')), findsNothing);
    },
  );

  testWidgets(
    'given an Admin, when they create a fixed amount coupon in USD forever, then the amount is sent in cents',
    (tester) async {
      final api = _fake(coupons: [])
        ..on(
          'POST $_api/coupons',
          FakeResponse(201, envelope({'coupon': _coupon('c-4', 'TEN')})),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _openForm(tester);
      await tester.enterText(find.byKey(const Key('coupon-code')), 'TEN');
      await _tap(tester, 'coupon-kind-amount');
      await tester.enterText(find.byKey(const Key('coupon-amount')), '10');
      await _tap(tester, 'coupon-currency-USD');
      await _tap(tester, 'coupon-duration-Forever');
      await _save(tester);

      final body =
          api.requests.singleWhere((r) => r.method == 'POST').body!
              as Map<String, Object?>;
      expect(
        [
          body['percentOff'],
          body['amountOff'],
          body['currency'],
          body['duration'],
          body['durationPeriods'],
        ],
        [null, 1000, 'USD', 'Forever', null],
      );
    },
  );

  testWidgets(
    'given a code with spaces, when an Admin saves the coupon, then the form says so and sends nothing',
    (tester) async {
      final api = _fake(coupons: []);
      await pumpApp(tester, api, at: _page, session: _member());

      await _openForm(tester);
      await tester.enterText(find.byKey(const Key('coupon-code')), 'no spaces');
      await tester.enterText(find.byKey(const Key('coupon-percent')), '10');
      await _save(tester);

      expect(
        find.text('Use up to 50 letters, digits, hyphens and underscores.'),
        findsOneWidget,
      );
      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
    },
  );

  testWidgets(
    'given a code already in use, when an Admin saves the coupon, then the form shows why and stays open',
    (tester) async {
      final api = _fake(coupons: [])
        ..on(
          'POST $_api/coupons',
          FakeResponse(
            409,
            envelope(
              null,
              errors: ['This code is already used in this seller.'],
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _openForm(tester);
      await tester.enterText(find.byKey(const Key('coupon-code')), 'SAVE10');
      await tester.enterText(find.byKey(const Key('coupon-percent')), '10');
      await _save(tester);

      expect(
        find.text('This code is already used in this seller.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('coupon-save')), findsOneWidget);
    },
  );

  testWidgets(
    'given a coupon, when an Admin archives it and confirms, then it is archived',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/coupons/c-1/archive',
          FakeResponse(
            200,
            envelope({
              'coupon': _coupon(
                'c-1',
                'SAVE10',
                archivedAt: '2026-12-13T00:00:00Z',
              ),
            }),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('archive-coupon-c-1')));
      await tester.pumpAndSettle();
      expect(find.text('Archive SAVE10?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('archive-confirm')));
      await tester.pumpAndSettle();

      expect(
        api.requests.where((r) => r.path == '$_api/coupons/c-1/archive'),
        hasLength(1),
      );
      expect(find.text('Coupon archived.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a Viewer, when they open the coupons page, then they read it but change nothing',
    (tester) async {
      await pumpApp(
        tester,
        _fake(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.text('SAVE10'), findsOneWidget);
      expect(
        find.text('Only Owners and Admins can change the catalogue.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('new-coupon')), findsNothing);
      expect(find.byKey(const Key('archive-coupon-c-1')), findsNothing);
    },
  );

  testWidgets(
    'given the catalogue, when a member opens the coupons, then the coupons page shows',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller/catalogue',
        session: _member(),
      );

      await tester.tap(find.byKey(const Key('open-coupons')));
      await tester.pumpAndSettle();

      expect(find.text('SAVE10'), findsOneWidget);
    },
  );
}
