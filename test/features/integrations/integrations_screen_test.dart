import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _page = '/sellers/$_seller/integrations';
const _api = '/api/sellers/$_seller';

Map<String, Object?> _key(String id, String prefix, {String? lastUsedAt}) => {
  'id': id,
  'prefix': prefix,
  'createdAt': '2026-12-01T10:00:00Z',
  'lastUsedAt': lastUsedAt,
  'revokedAt': null,
};

Map<String, Object?> _integration(
  String id,
  String name, {
  List<Map<String, Object?>> keys = const [],
  String? webhookUrl,
}) => {
  'id': id,
  'name': name,
  'deletedAt': null,
  'keys': keys,
  'webhookEndpoint': webhookUrl == null
      ? null
      : {'url': webhookUrl, 'secretSetAt': '2026-12-01T10:00:00Z'},
};

Map<String, Object?> _endpoint(String url, {String? secret}) => {
  'endpoint': {'url': url, 'secretSetAt': '2026-12-13T10:00:00Z'},
  'secret': secret,
};

FakeApi _fake({
  String role = 'Admin',
  List<Map<String, Object?>>? integrations,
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
    'GET $_api/integrations',
    FakeResponse(
      200,
      envelope({
        'integrations':
            integrations ??
            [
              _integration(
                'i-1',
                'Heimdall',
                keys: [
                  _key(
                    'k-1',
                    'mk_abcdefghi',
                    lastUsedAt: '2026-12-02T10:00:00Z',
                  ),
                  _key('k-2', 'mk_jklmnopqr'),
                ],
              ),
            ],
      }),
    ),
  );

Session _member() => testSession(role: SessionRole.member);

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given an integration with keys, when a member opens the page, then each key shows its prefix and use, never a key',
    (tester) async {
      await pumpApp(tester, _fake(), at: _page, session: _member());

      expect(find.text('Integrations'), findsOneWidget);
      expect(find.text('Heimdall'), findsOneWidget);
      expect(find.textContaining('mk_abcdefghi…'), findsOneWidget);
      expect(find.textContaining('Last used'), findsOneWidget);
      expect(find.textContaining('Never used'), findsOneWidget);
      expect(find.byKey(const Key('revoke-key-k-1')), findsOneWidget);
    },
  );

  testWidgets(
    'given an Admin, when they create an integration, then its name is sent and the list read again',
    (tester) async {
      final api = _fake(integrations: [])
        ..on(
          'POST $_api/integrations',
          FakeResponse(
            201,
            envelope({'integration': _integration('i-2', 'Shop')}),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('No integrations yet.'), findsOneWidget);
      await _tap(tester, 'new-integration');
      await tester.enterText(find.byKey(const Key('integration-name')), 'Shop');
      await _tap(tester, 'integration-save');

      final body =
          api.requests.singleWhere((r) => r.method == 'POST').body!
              as Map<String, Object?>;
      expect(body['name'], 'Shop');
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/integrations',
        ),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given a name in use, when an Admin saves it, then the dialog shows why and stays open',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/integrations',
          FakeResponse(
            409,
            envelope(
              null,
              errors: [
                'Another integration of this seller already has this name.',
              ],
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'new-integration');
      await tester.enterText(
        find.byKey(const Key('integration-name')),
        'heimdall',
      );
      await _tap(tester, 'integration-save');

      expect(
        find.text('Another integration of this seller already has this name.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('integration-save')), findsOneWidget);
    },
  );

  testWidgets(
    'given an integration, when an Admin creates a key, then it is shown once in full and the list read again',
    (tester) async {
      const secret = 'mk_abcdefghijklmnopqrstuvwxyz0123456789ABCDEFG';
      final api = _fake()
        ..on(
          'POST $_api/integrations/i-1/api-keys',
          FakeResponse(
            201,
            envelope({'key': _key('k-3', 'mk_abcdefghi'), 'secret': secret}),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'new-key-i-1');

      expect(find.text(secret), findsOneWidget);
      expect(
        find.text('Copy this key now: it will not be shown again.'),
        findsOneWidget,
      );
      await _tap(tester, 'key-done');
      expect(find.text(secret), findsNothing);
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/integrations',
        ),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given a key, when an Admin revokes it and confirms, then it is revoked',
    (tester) async {
      final api = _fake()
        ..on(
          'DELETE $_api/integrations/i-1/api-keys/k-2',
          FakeResponse(200, envelope({'key': _key('k-2', 'mk_jklmnopqr')})),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'revoke-key-k-2');
      expect(find.text('Revoke mk_jklmnopqr…?'), findsOneWidget);
      await _tap(tester, 'revoke-confirm');

      expect(
        api.requests.where(
          (r) =>
              r.method == 'DELETE' &&
              r.path == '$_api/integrations/i-1/api-keys/k-2',
        ),
        hasLength(1),
      );
      expect(find.text('API key revoked.'), findsOneWidget);
    },
  );

  testWidgets(
    'given an integration, when an Admin deletes it and confirms, then it is deleted',
    (tester) async {
      final api = _fake()
        ..on(
          'DELETE $_api/integrations/i-1',
          FakeResponse(
            200,
            envelope({'integration': _integration('i-1', 'Heimdall')}),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'delete-integration-i-1');
      expect(find.text('Delete Heimdall?'), findsOneWidget);
      await _tap(tester, 'delete-confirm');

      expect(
        api.requests.where(
          (r) => r.method == 'DELETE' && r.path == '$_api/integrations/i-1',
        ),
        hasLength(1),
      );
      expect(find.text('Integration deleted.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a Viewer, when they open the page, then they read it without key actions',
    (tester) async {
      await pumpApp(
        tester,
        _fake(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.text('Heimdall'), findsOneWidget);
      expect(
        find.text('Only Owners and Admins can change integrations.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('new-integration')), findsNothing);
      expect(find.byKey(const Key('new-key-i-1')), findsNothing);
      expect(find.byKey(const Key('revoke-key-k-1')), findsNothing);
      expect(find.byKey(const Key('delete-integration-i-1')), findsNothing);
    },
  );

  testWidgets(
    'given the seller home, when a member opens integrations, then the integrations page shows',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller',
        session: _member(),
      );

      await _tap(tester, 'open-integrations');

      expect(find.text('Heimdall'), findsOneWidget);
    },
  );

  testWidgets(
    'given an integration without an endpoint, when an Admin sets one, then its signing secret is shown once',
    (tester) async {
      const secret = 'whsec_c2VjcmV0c2VjcmV0c2VjcmV0c2VjcmV0c2VjcmV0MTI=';
      final api = _fake()
        ..on(
          'PUT $_api/integrations/i-1/webhook-endpoint',
          FakeResponse(
            201,
            envelope(
              _endpoint('https://app.example.com/moneta', secret: secret),
            ),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.text('No webhook endpoint.'), findsOneWidget);
      await _tap(tester, 'set-endpoint-i-1');
      await tester.enterText(
        find.byKey(const Key('endpoint-url')),
        'https://app.example.com/moneta',
      );
      await _tap(tester, 'endpoint-save');

      final body =
          api.requests.singleWhere((r) => r.method == 'PUT').body!
              as Map<String, Object?>;
      expect(body['url'], 'https://app.example.com/moneta');
      expect(find.text(secret), findsOneWidget);
      expect(
        find.text('Copy this secret now: it will not be shown again.'),
        findsOneWidget,
      );
      await _tap(tester, 'key-done');
      expect(find.text(secret), findsNothing);
    },
  );

  testWidgets(
    'given an http address, when an Admin saves it, then the dialog says so and sends nothing',
    (tester) async {
      final api = _fake();
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'set-endpoint-i-1');
      await tester.enterText(
        find.byKey(const Key('endpoint-url')),
        'http://app.example.com/moneta',
      );
      await _tap(tester, 'endpoint-save');

      expect(find.text('Enter an https address.'), findsOneWidget);
      expect(api.requests.where((r) => r.method == 'PUT'), isEmpty);
    },
  );

  testWidgets(
    'given an endpoint, when an Admin changes its address, then no secret is shown',
    (tester) async {
      final api =
          _fake(
            integrations: [
              _integration(
                'i-1',
                'Heimdall',
                webhookUrl: 'https://old.example.com',
              ),
            ],
          )..on(
            'PUT $_api/integrations/i-1/webhook-endpoint',
            FakeResponse(200, envelope(_endpoint('https://new.example.com'))),
          );
      await pumpApp(tester, api, at: _page, session: _member());

      expect(find.textContaining('https://old.example.com'), findsOneWidget);
      await _tap(tester, 'set-endpoint-i-1');
      await tester.enterText(
        find.byKey(const Key('endpoint-url')),
        'https://new.example.com',
      );
      await _tap(tester, 'endpoint-save');

      expect(find.byKey(const Key('key-done')), findsNothing);
      expect(
        api.requests.where(
          (r) => r.method == 'GET' && r.path == '$_api/integrations',
        ),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given an endpoint, when an Admin replaces its secret and confirms, then the new one is shown once',
    (tester) async {
      const secret = 'whsec_bmV3c2VjcmV0bmV3c2VjcmV0bmV3c2VjcmV0bmV3MTI=';
      final api =
          _fake(
            integrations: [
              _integration(
                'i-1',
                'Heimdall',
                webhookUrl: 'https://app.example.com',
              ),
            ],
          )..on(
            'POST $_api/integrations/i-1/webhook-endpoint/secret',
            FakeResponse(
              200,
              envelope(_endpoint('https://app.example.com', secret: secret)),
            ),
          );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'replace-secret-i-1');
      expect(find.text('Replace the signing secret?'), findsOneWidget);
      await _tap(tester, 'replace-confirm');

      expect(find.text(secret), findsOneWidget);
    },
  );

  testWidgets(
    'given an endpoint, when an Admin removes it and confirms, then it is removed',
    (tester) async {
      final api =
          _fake(
            integrations: [
              _integration(
                'i-1',
                'Heimdall',
                webhookUrl: 'https://app.example.com',
              ),
            ],
          )..on(
            'DELETE $_api/integrations/i-1/webhook-endpoint',
            FakeResponse(200, envelope({'endpoint': null, 'secret': null})),
          );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'remove-endpoint-i-1');
      await _tap(tester, 'remove-confirm');

      expect(
        api.requests.where(
          (r) =>
              r.method == 'DELETE' &&
              r.path == '$_api/integrations/i-1/webhook-endpoint',
        ),
        hasLength(1),
      );
      expect(find.text('Webhook endpoint removed.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a Viewer, when an integration has an endpoint, then they see it without changing it',
    (tester) async {
      await pumpApp(
        tester,
        _fake(
          role: 'Viewer',
          integrations: [
            _integration(
              'i-1',
              'Heimdall',
              webhookUrl: 'https://app.example.com',
            ),
          ],
        ),
        at: _page,
        session: _member(),
      );

      expect(find.textContaining('https://app.example.com'), findsOneWidget);
      expect(find.byKey(const Key('set-endpoint-i-1')), findsNothing);
      expect(find.byKey(const Key('replace-secret-i-1')), findsNothing);
      expect(find.byKey(const Key('remove-endpoint-i-1')), findsNothing);
    },
  );
}
