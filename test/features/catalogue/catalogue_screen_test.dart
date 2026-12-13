import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/catalogue';
const _products = '/api/sellers/$_seller/products';

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _product(
  String id,
  String name, {
  String kind = 'Plan',
  String? description,
  String? archivedAt,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'kind': kind,
  'archivedAt': archivedAt,
};

FakeApi _api({String role = 'Admin', List<Map<String, Object?>>? products}) =>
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
        'GET $_products',
        FakeResponse(
          200,
          envelope({
            'products':
                products ??
                [
                  _product('p-1', 'Pro plan', description: 'Everything'),
                  _product(
                    'p-2',
                    'Old book',
                    kind: 'OneOff',
                    archivedAt: '2026-12-01T00:00:00Z',
                  ),
                ],
          }),
        ),
      );

void main() {
  testWidgets(
    'given an Admin, when they open the catalogue, then each product shows with its kind and whether it is archived',
    (tester) async {
      await pumpApp(tester, _api(), at: _page, session: _member());

      expect(find.text('Catalogue'), findsOneWidget);
      expect(find.text('Pro plan'), findsOneWidget);
      expect(find.text('Plan · Everything'), findsOneWidget);
      expect(find.text('One-off · Archived'), findsOneWidget);
      expect(find.byKey(const Key('archive-p-2')), findsNothing);
      expect(find.byKey(const Key('archive-p-1')), findsOneWidget);
    },
  );

  testWidgets(
    'given an Admin, when they create a one-off product, then it is sent and the catalogue is read again',
    (tester) async {
      final api = _api(products: [])
        ..on(
          'POST $_products',
          FakeResponse(201, envelope(_product('p-3', 'Ebook', kind: 'OneOff'))),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('No products yet.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('new-product')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('product-name')), 'Ebook');
      await tester.enterText(
        find.byKey(const Key('product-description')),
        'A guide',
      );
      await tester.tap(find.byKey(const Key('product-kind-OneOff')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('product-save')));
      await tester.pumpAndSettle();

      final post = api.requests.singleWhere((r) => r.method == 'POST');
      expect(post.body, {
        'name': 'Ebook',
        'description': 'A guide',
        'kind': 'OneOff',
      });
      expect(
        api.requests.where((r) => r.method == 'GET' && r.path == _products),
        hasLength(2),
      );
      expect(find.byKey(const Key('product-save')), findsNothing);
    },
  );

  testWidgets(
    'given the API refuses a product, when an Admin saves it, then the form says why and stays open',
    (tester) async {
      final api = _api(products: [])
        ..on(
          'POST $_products',
          FakeResponse(
            400,
            envelope(null, errors: ['Name must be at most 200 characters.']),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('new-product')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('product-name')), 'Long');
      await tester.tap(find.byKey(const Key('product-save')));
      await tester.pumpAndSettle();

      expect(find.text('Name must be at most 200 characters.'), findsOneWidget);
      expect(find.byKey(const Key('product-save')), findsOneWidget);
    },
  );

  testWidgets(
    'given a product, when an Admin renames it, then the new name and description are sent without its kind',
    (tester) async {
      final api = _api()
        ..on(
          'PUT $_products/p-1',
          FakeResponse(200, envelope(_product('p-1', 'Pro plus'))),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('edit-p-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('product-kind-Plan')), findsNothing);
      await tester.enterText(find.byKey(const Key('product-name')), 'Pro plus');
      await tester.tap(find.byKey(const Key('product-save')));
      await tester.pumpAndSettle();

      final put = api.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.body, {'name': 'Pro plus', 'description': 'Everything'});
    },
  );

  testWidgets(
    'given a product, when an Admin archives it and confirms, then it is archived',
    (tester) async {
      final api = _api()
        ..on(
          'POST $_products/p-1/archive',
          FakeResponse(
            200,
            envelope(
              _product('p-1', 'Pro plan', archivedAt: '2026-12-13T00:00:00Z'),
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('archive-p-1')));
      await tester.pumpAndSettle();
      expect(find.text('Archive Pro plan?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('archive-confirm')));
      await tester.pumpAndSettle();

      expect(
        api.requests.where(
          (r) => r.method == 'POST' && r.path == '$_products/p-1/archive',
        ),
        hasLength(1),
      );
      expect(find.text('Product archived.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a Viewer, when they open the catalogue, then they read it but change nothing',
    (tester) async {
      await pumpApp(
        tester,
        _api(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.text('Pro plan'), findsOneWidget);
      expect(
        find.text('Only Owners and Admins can change the catalogue.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('new-product')), findsNothing);
      expect(find.byKey(const Key('edit-p-1')), findsNothing);
    },
  );

  testWidgets(
    'given the seller area, when a member opens the catalogue, then the catalogue shows',
    (tester) async {
      await pumpApp(
        tester,
        _api(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await tester.tap(find.byKey(const Key('open-catalogue')));
      await tester.pumpAndSettle();

      expect(find.text('Pro plan'), findsOneWidget);
    },
  );
}
