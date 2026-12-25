import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/settings';
const _settings = '/api/sellers/$_seller/settings';

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _stored({
  String? taxNumber = '11222333000181',
  int suspensionDays = 30,
}) => {
  'name': 'Alpha',
  'country': 'BR',
  'taxNumber': taxNumber,
  'suspensionDays': suspensionDays,
  'retentionYears': 5,
  'customerCouponCodes': false,
  'invoicesOn': false,
};

FakeApi _api({String role = 'Owner', String state = 'Active'}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: role, state: state)],
      }),
    ),
  )
  ..on('GET $_settings', FakeResponse(200, envelope(_stored())));

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('settings-save')));
  await tester.tap(find.byKey(const Key('settings-save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given something typed on a phone, when the phone turns to landscape and back, then the field keeps its state and what was typed',
    (tester) async {
      await pumpApp(
        tester,
        _api(),
        at: _page,
        session: _member(),
        size: const Size(360, 760),
      );
      const field = Key('settings-name');
      await tester.ensureVisible(find.byKey(field));
      await tester.enterText(find.byKey(field), 'typed@example.com');
      final state = tester.state(find.byKey(field));
      String typed() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(field),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text;

      for (final size in const [Size(760, 360), Size(360, 760)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();

        expect(tester.state(find.byKey(field)), same(state), reason: '$size');
        expect(typed(), 'typed@example.com', reason: '$size');
      }
    },
  );

  for (final (width, across) in const [(360.0, true), (1440.0, false)]) {
    testWidgets(
      'given an Owner at $width, when the settings show, then Save ${across ? 'runs across the form' : 'keeps its own width at the form\'s start'}',
      (tester) async {
        await pumpApp(
          tester,
          _api(),
          at: _page,
          session: _member(),
          size: Size(width, 900),
        );

        final save = tester.getRect(find.byKey(const Key('settings-save')));
        final field = tester.getRect(find.byKey(const Key('settings-name')));
        expect(save.left, field.left);
        expect(save.width == field.width, across);
      },
    );
  }

  testWidgets(
    'given an Owner, when they change the suspension period and save, then every setting is sent and it says so',
    (tester) async {
      final api = _api()
        ..route('PUT $_settings', (request) {
          final body = request.body as Map;
          return FakeResponse(
            200,
            envelope(_stored(suspensionDays: body['suspensionDays'] as int)),
          );
        });
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('Alpha'), findsWidgets);
      expect(find.text('11222333000181'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('settings-suspension-days')),
        '45',
      );
      await _save(tester);

      expect(api.requests.lastWhere((r) => r.method == 'PUT').body, {
        'name': 'Alpha',
        'country': 'BR',
        'taxNumber': '11222333000181',
        'suspensionDays': 45,
        'retentionYears': 5,
        'customerCouponCodes': false,
      });
      expect(find.text('Settings saved.'), findsOneWidget);
    },
  );

  testWidgets(
    'given an Admin, when they allow coupon codes and save, then the choice is sent',
    (tester) async {
      final api = _api(role: 'Admin')
        ..on('PUT $_settings', FakeResponse(200, envelope(_stored())));
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.tap(find.byKey(const Key('settings-coupon-codes')));
      await tester.pumpAndSettle();
      await _save(tester);

      expect(
        (api.requests.lastWhere((r) => r.method == 'PUT').body
            as Map)['customerCouponCodes'],
        isTrue,
      );
    },
  );

  testWidgets(
    'given a Viewer, when the settings open, then they are read-only and say who may change them',
    (tester) async {
      await pumpApp(
        tester,
        _api(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.byKey(const Key('settings-save')), findsNothing);
      expect(
        find.text('Only Owners and Admins can change the settings.'),
        findsOneWidget,
      );
      final name = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('settings-name')),
          matching: find.byType(TextField),
        ),
      );
      expect(name.enabled, isFalse);
    },
  );

  testWidgets(
    'given a suspended seller, when its Owner opens the settings, then they are read-only',
    (tester) async {
      await pumpApp(
        tester,
        _api(state: 'Suspended'),
        at: _page,
        session: _member(),
      );

      expect(find.byKey(const Key('settings-save')), findsNothing);
    },
  );

  testWidgets(
    'given the API refuses fields, when saved, then each field says why',
    (tester) async {
      final api = _api()
        ..on(
          'PUT $_settings',
          FakeResponse(
            400,
            envelope(
              null,
              errors: [
                'Tax number must be a valid CNPJ or CPF.',
                'Retention period must be at most 100 years.',
              ],
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _save(tester);

      expect(find.text('Enter a valid CNPJ or CPF'), findsOneWidget);
      expect(find.text('Between 5 and 100 years'), findsOneWidget);
    },
  );

  testWidgets(
    'given an out-of-range period, when saved, then nothing is sent and the field says why',
    (tester) async {
      final api = _api();
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.enterText(
        find.byKey(const Key('settings-suspension-days')),
        '91',
      );
      await _save(tester);

      expect(find.text('Between 1 and 90 days'), findsOneWidget);
      expect(api.requests.where((r) => r.method == 'PUT'), isEmpty);
    },
  );

  testWidgets(
    'given invoices on, when the tax number is cleared and saved, then it says to turn invoices off first',
    (tester) async {
      final api = _api()
        ..on(
          'PUT $_settings',
          FakeResponse(
            409,
            envelope(
              null,
              errors: ['Turn invoices off before clearing the tax number.'],
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.enterText(find.byKey(const Key('settings-tax-number')), '');
      await _save(tester);

      expect(
        (api.requests.lastWhere((r) => r.method == 'PUT').body
            as Map)['taxNumber'],
        isNull,
      );
      expect(
        find.text('Turn invoices off before clearing the tax number.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a seller area, when the member opens the settings, then the settings page opens',
    (tester) async {
      await pumpApp(
        tester,
        _api(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await tester.tap(find.byKey(const Key('open-settings')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('settings-suspension-days')), findsOneWidget);
    },
  );

  testWidgets(
    'given a member, when they read the settings, then their customers\' sign-in page is given (UC-38 step 1)',
    (tester) async {
      await pumpApp(
        tester,
        _api(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      final address = tester.widget<SelectableText>(
        find.byKey(const Key('settings-customer-sign-in')),
      );
      expect(address.data, endsWith('/customer-area/sign-in/$_seller'));
    },
  );
}
