import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/integrations/domain/integrations.dart';
import 'package:moneta_ui/features/integrations/presentation/deliveries_screen.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller';
const _page = '/sellers/$_seller/integrations/i-1/deliveries';

Map<String, Object?> _delivery(
  String id,
  String eventId, {
  String type = 'checkout.paid',
  String state = 'Delivered',
  int attempts = 1,
  int? status = 200,
  String? nextAttemptAt,
}) => {
  'id': id,
  'eventId': eventId,
  'eventType': type,
  'state': state,
  'attempts': attempts,
  'createdAt': '2026-12-13T10:00:00Z',
  'lastAttemptAt': '2026-12-13T10:00:01Z',
  'lastStatusCode': status,
  'lastDurationMs': 120,
  'nextAttemptAt': nextAttemptAt,
};

FakeApi _fake({String role = 'Admin'}) => FakeApi()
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
        'integrations': [
          {
            'id': 'i-1',
            'name': 'Heimdall',
            'deletedAt': null,
            'keys': <Object?>[],
            'webhookEndpoint': {
              'url': 'https://app.example.com',
              'secretSetAt': '2026-12-01T10:00:00Z',
            },
          },
        ],
      }),
    ),
  )
  ..on(
    'GET $_api/integrations/i-1/deliveries',
    FakeResponse(
      200,
      envelope({
        'deliveries': [
          _delivery(
            'd-2',
            'e-2',
            type: 'subscription.created',
            state: 'Pending',
            attempts: 2,
            status: 503,
            nextAttemptAt: '2026-12-13T10:06:00Z',
          ),
          _delivery('d-1', 'e-1'),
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
  test('given each delivery state, when toned, then delivered reads as success, waiting as info, retrying as warning, given up as error', () {
    Delivery delivery(String state, int attempts) => Delivery(
      id: 'd',
      eventId: 'e',
      eventType: 'checkout.paid',
      state: state,
      attempts: attempts,
      createdAt: DateTime.utc(2026, 12, 13),
    );

    expect(deliveryStateTone(delivery('Delivered', 1)), BifrostTone.success);
    expect(deliveryStateTone(delivery('Pending', 0)), BifrostTone.info);
    expect(deliveryStateTone(delivery('Pending', 2)), BifrostTone.warning);
    expect(deliveryStateTone(delivery('GivenUp', 8)), BifrostTone.error);
  });

  testWidgets(
    'given deliveries, when a member opens them, then each shows its event, state, attempts and last answer',
    (tester) async {
      await pumpApp(tester, _fake(), at: _page, session: _member());

      expect(find.text('Heimdall'), findsOneWidget);
      expect(find.text('Deliveries'), findsOneWidget);
      expect(find.text('subscription.created'), findsOneWidget);
      expect(find.textContaining('Retrying'), findsOneWidget);
      expect(find.textContaining('2 attempts'), findsOneWidget);
      expect(find.textContaining('HTTP 503'), findsOneWidget);
      expect(find.text('checkout.paid'), findsOneWidget);
      expect(find.textContaining('Delivered'), findsOneWidget);
    },
  );

  testWidgets(
    'given a delivered event, when an Admin resends it, then it is queued and the list read again',
    (tester) async {
      final api = _fake()
        ..on(
          'POST $_api/integrations/i-1/events/e-1/resend',
          FakeResponse(
            202,
            envelope({'delivery': _delivery('d-3', 'e-1', state: 'Pending')}),
          ),
        );
      await pumpApp(tester, api, at: _page, session: _member());

      await _tap(tester, 'resend-d-1');

      expect(
        api.requests.where(
          (r) =>
              r.method == 'POST' &&
              r.path == '$_api/integrations/i-1/events/e-1/resend',
        ),
        hasLength(1),
      );
      expect(find.text('Event queued for delivery.'), findsOneWidget);
      expect(
        api.requests.where(
          (r) =>
              r.method == 'GET' &&
              r.path == '$_api/integrations/i-1/deliveries',
        ),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'given a Viewer, when they open the deliveries, then they read them without resending',
    (tester) async {
      await pumpApp(
        tester,
        _fake(role: 'Viewer'),
        at: _page,
        session: _member(),
      );

      expect(find.text('checkout.paid'), findsOneWidget);
      expect(find.byKey(const Key('resend-d-1')), findsNothing);
    },
  );

  testWidgets(
    'given the integrations page, when a member opens an integration\'s deliveries, then they show',
    (tester) async {
      await pumpApp(
        tester,
        _fake(),
        at: '/sellers/$_seller/integrations',
        session: _member(),
      );

      await _tap(tester, 'open-deliveries-i-1');

      expect(find.text('subscription.created'), findsOneWidget);
    },
  );
}
