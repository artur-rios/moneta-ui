import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/manual-pix';
const _manualPix = '/api/sellers/$_seller/manual-pix';

const _key = Key('manual-pix-key');
const _name = Key('manual-pix-receiver-name');
const _city = Key('manual-pix-receiver-city');
const _submit = Key('manual-pix-submit');
const _turnOff = Key('manual-pix-turn-off');

Session _member() => testSession(role: SessionRole.member);

Map<String, Object?> _never() => {
  'on': false,
  'pixKey': null,
  'receiverName': null,
  'receiverCity': null,
};

Map<String, Object?> _setting({
  bool on = true,
  String pixKey = '52998224725',
  String receiverName = 'Ada Lovelace',
  String receiverCity = 'Sao Paulo',
}) => {
  'on': on,
  'pixKey': pixKey,
  'receiverName': receiverName,
  'receiverCity': receiverCity,
};

FakeApi _api({
  String role = 'Owner',
  String state = 'Active',
  Map<String, Object?>? stored,
}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: role, state: state)],
      }),
    ),
  )
  ..on('GET $_manualPix', FakeResponse(200, envelope(stored ?? _never())));

String _text(WidgetTester tester, Key field) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(field),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

bool _enabled(WidgetTester tester, Key field) =>
    tester
        .widget<TextField>(
          find.descendant(
            of: find.byKey(field),
            matching: find.byType(TextField),
          ),
        )
        .enabled ??
    true;

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given an Owner of a seller that never had manual Pix, when they enter the key, the name and the city and turn it on, then it is sent, shown on as kept, and Turn off is offered',
    (tester) async {
      final api = _api()
        ..on('PUT $_manualPix', FakeResponse(200, envelope(_setting())));
      await pumpApp(tester, api, at: _page, session: _member());

      // UC-11 step 1: the page says the payments are confirmed by hand.
      expect(find.textContaining('confirm it by hand'), findsOneWidget);
      expect(find.text('Off'), findsOneWidget);
      expect(find.byKey(_turnOff), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Turn on'), findsOneWidget);

      await tester.enterText(find.byKey(_key), ' 529.982.247-25 ');
      await tester.enterText(find.byKey(_name), ' Ada Lovelace ');
      await tester.enterText(find.byKey(_city), 'Sao Paulo');
      await _tap(tester, _submit);

      final put = api.requests.singleWhere((r) => r.method == 'PUT');
      expect(put.body, {
        'pixKey': '529.982.247-25',
        'receiverName': 'Ada Lovelace',
        'receiverCity': 'Sao Paulo',
      });
      expect(find.text('Manual Pix turned on.'), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
      expect(_text(tester, _key), '52998224725');
      expect(find.byKey(_turnOff), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
    },
  );

  testWidgets(
    'given manual Pix on, when the Owner opens the page and turns it off, then it is deleted, shown off with its key kept, and Turn off is gone',
    (tester) async {
      final api = _api(stored: _setting())
        ..on(
          'DELETE $_manualPix',
          FakeResponse(200, envelope(_setting(on: false))),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('On'), findsOneWidget);
      expect(_text(tester, _key), '52998224725');
      expect(_text(tester, _name), 'Ada Lovelace');
      expect(_text(tester, _city), 'Sao Paulo');

      await _tap(tester, _turnOff);

      expect(api.requests.where((r) => r.method == 'DELETE'), hasLength(1));
      expect(find.text('Manual Pix turned off.'), findsOneWidget);
      expect(find.text('Off'), findsOneWidget);
      expect(find.byKey(_turnOff), findsNothing);
      expect(_text(tester, _key), '52998224725');
      expect(find.widgetWithText(FilledButton, 'Turn on'), findsOneWidget);
    },
  );

  testWidgets(
    'given manual Pix on, when the Owner changes the city and saves, then the three fields are sent and the page says it was saved',
    (tester) async {
      final api = _api(stored: _setting())
        ..on(
          'PUT $_manualPix',
          FakeResponse(200, envelope(_setting(receiverCity: 'Campinas'))),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.enterText(find.byKey(_city), 'Campinas');
      await _tap(tester, _submit);

      expect(api.requests.singleWhere((r) => r.method == 'PUT').body, {
        'pixKey': '52998224725',
        'receiverName': 'Ada Lovelace',
        'receiverCity': 'Campinas',
      });
      expect(find.text('Manual Pix saved.'), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
    },
  );

  testWidgets(
    'given empty fields, when the Owner turns manual Pix on, then each field says it is required and nothing is sent',
    (tester) async {
      final api = _api();
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, _submit);

      expect(find.text('Required'), findsNWidgets(3));
      expect(api.requests.where((r) => r.method == 'PUT'), isEmpty);
    },
  );

  testWidgets(
    'given a name and a city longer than a QR code carries, when the Owner types them, then the fields stop at 25 and 15 characters',
    (tester) async {
      await pumpApp(tester, _api(), at: _page, session: _member());

      await tester.enterText(find.byKey(_name), 'n' * 30);
      await tester.enterText(find.byKey(_city), 'c' * 30);
      await tester.pump();

      expect(_text(tester, _name), 'n' * 25);
      expect(_text(tester, _city), 'c' * 15);
    },
  );

  testWidgets(
    'given the API refuses the key, the name and the city, when the Owner turns manual Pix on, then each field shows its error and it stays off',
    (tester) async {
      final api = _api()
        ..on(
          'PUT $_manualPix',
          FakeResponse(
            400,
            envelope(
              null,
              errors: [
                'Pix key must be a valid CPF, CNPJ, email, phone or random key.',
                "Receiver's name must be at most 25 characters.",
                "Receiver's city is required.",
              ],
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await tester.enterText(find.byKey(_key), '11987654321');
      await tester.enterText(find.byKey(_name), 'Ada Lovelace');
      await tester.enterText(find.byKey(_city), 'Sao Paulo');
      await _tap(tester, _submit);

      // AF-02.
      expect(
        find.descendant(
          of: find.byKey(_key),
          matching: find.text(
            'Enter a valid CPF, CNPJ, email, phone (+55…) or random key.',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(_name),
          matching: find.text('At most 25 characters'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(_city), matching: find.text('Required')),
        findsOneWidget,
      );
      expect(find.text('Off'), findsOneWidget);
      expect(find.text('Manual Pix turned on.'), findsNothing);
    },
  );

  for (final role in const ['Admin', 'Viewer']) {
    testWidgets(
      'given manual Pix on, when $role opens the page, then they see it on with its key, name and city and can change nothing',
      (tester) async {
        final api = _api(role: role, stored: _setting());
        await pumpApp(tester, api, at: _page, session: _member());

        // AF-01.
        expect(
          find.text('Only Owners can turn manual Pix on and off.'),
          findsOneWidget,
        );
        expect(find.text('On'), findsOneWidget);
        expect(_text(tester, _key), '52998224725');
        expect(_text(tester, _name), 'Ada Lovelace');
        expect(_text(tester, _city), 'Sao Paulo');
        expect(_enabled(tester, _key), isFalse);
        expect(_enabled(tester, _name), isFalse);
        expect(_enabled(tester, _city), isFalse);
        expect(find.byKey(_submit), findsNothing);
        expect(find.byKey(_turnOff), findsNothing);
      },
    );
  }

  testWidgets(
    'given a suspended seller with manual Pix on, when its Owner opens the page, then it is shown read-only',
    (tester) async {
      final api = _api(state: 'Suspended', stored: _setting());
      await pumpApp(tester, api, at: _page, session: _member());

      // AF-04.
      expect(find.text('On'), findsOneWidget);
      expect(_enabled(tester, _key), isFalse);
      expect(find.byKey(_submit), findsNothing);
      expect(find.byKey(_turnOff), findsNothing);
    },
  );

  testWidgets(
    'given the API refuses for another reason, when the Owner turns manual Pix on or off, then the page says Moneta is unavailable and keeps what it showed',
    (tester) async {
      final api = _api(stored: _setting())
        ..on(
          'PUT $_manualPix',
          FakeResponse(
            403,
            envelope(
              null,
              errors: ['Your role in this seller does not allow this.'],
            ),
          ),
        )
        ..on('DELETE $_manualPix', const FakeResponse(503));
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, _submit);
      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
      ScaffoldMessenger.of(tester.element(find.byKey(_submit)))
          .clearSnackBars();
      await tester.pumpAndSettle();

      await _tap(tester, _turnOff);
      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
      expect(find.text('On'), findsOneWidget);
      expect(find.byKey(_turnOff), findsOneWidget);
    },
  );

  testWidgets(
    'given the setting cannot be read, when a member opens the page, then it says Moneta is unavailable and shows no form',
    (tester) async {
      final api = _api()..on('GET $_manualPix', const FakeResponse(503));
      await pumpApp(tester, api, at: _page, session: _member());

      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
      expect(find.byKey(_key), findsNothing);
    },
  );

  testWidgets(
    'given the payment accounts page, when a member opens Manual Pix, then the manual Pix page shows',
    (tester) async {
      final api = _api(stored: _setting())
        ..on(
          'GET /api/payment-companies',
          FakeResponse(200, envelope({'companies': <Object?>[]})),
        )
        ..on(
          'GET /api/sellers/$_seller/payment-accounts',
          FakeResponse(200, envelope({'accounts': <Object?>[]})),
        );
      await pumpApp(
        tester,
        api,
        at: '/sellers/$_seller/payment-accounts',
        session: _member(),
      );

      await _tap(tester, const Key('open-manual-pix'));

      expect(find.byKey(_key), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
    },
  );

  testWidgets(
    'given a Portuguese browser, when the Owner opens the page, then it is in Portuguese',
    (tester) async {
      await pumpApp(
        tester,
        _api(),
        at: _page,
        session: _member(),
        locale: const Locale('pt', 'BR'),
      );

      expect(find.text('Pix manual'), findsWidgets);
      expect(find.textContaining('confirmar manualmente'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Ativar'), findsOneWidget);
    },
  );
}
