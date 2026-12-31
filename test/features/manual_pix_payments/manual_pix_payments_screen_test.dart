import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/money.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller/manual-pix-payments';
const _page = '/sellers/$_seller/manual-pix-payments';
final _amount = formatMoney(4990, 'BRL', 'en');

Map<String, Object?> _payment({
  required String id,
  String reference = 'K7M2Q9XA4B',
  String? email = 'ada@example.com',
  String state = 'Pending',
  String checkoutState = 'Processing',
  bool returnOutsideMoneta = false,
}) => {
  'id': id,
  'amount': 4990,
  'currency': 'BRL',
  'reference': reference,
  'state': state,
  'createdAt': '2026-12-31T10:00:00Z',
  'settledAt': state == 'Pending' ? null : '2026-12-31T12:00:00Z',
  'customerId': 'c-$id',
  'customerName': email == null ? null : 'Ada',
  'customerEmail': email,
  'productName': 'Pro',
  'checkoutState': checkoutState,
  'checkoutExpiresAt': '2026-12-31T12:00:00Z',
  'returnOutsideMoneta': returnOutsideMoneta,
};

/// The seller's list, which loses a payment once it is answered.
class _Harness {
  _Harness({
    String role = 'Owner',
    String state = 'Active',
    List<Map<String, Object?>>? payments,
    bool more = false,
  }) : waiting =
           payments ??
           [
             _payment(id: 'p-1'),
             _payment(id: 'p-2', reference: 'ZZ99ZZ99ZZ', email: null),
           ] {
    api
      ..on(
        'GET /api/me/sellers',
        FakeResponse(
          200,
          envelope({
            'sellers': [membership(_seller, 'Alpha', role: role, state: state)],
          }),
        ),
      )
      ..route(
        'GET $_api',
        (_) => FakeResponse(200, envelope({'payments': waiting, 'more': more})),
      );
  }

  final api = FakeApi();
  List<Map<String, Object?>> waiting;

  /// Answers [answer] on the payment [id] with [status], and takes it off the list when it was answered.
  void answers(
    String id,
    String answer,
    int status, {
    Map<String, Object?>? payment,
    List<String> errors = const [],
  }) => api.route('POST $_api/$id/$answer', (_) {
    if (status != 403) {
      waiting = [
        for (final waiting in waiting)
          if (waiting['id'] != id) waiting,
      ];
    }
    return FakeResponse(
      status,
      envelope(payment == null ? null : {'payment': payment}, errors: errors),
    );
  });

  List<FakeRequest> posts() => [
    for (final request in api.requests)
      if (request.method == 'POST') request,
  ];

  Future<void> pump(WidgetTester tester, {String at = _page}) => pumpApp(
    tester,
    api,
    at: at,
    session: testSession(role: SessionRole.member),
  );
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given payments waiting, when an Owner opens them, then each shows who, how much and the reference to look for',
    (tester) async {
      final harness = _Harness();

      await harness.pump(tester);

      expect(find.text('Manual Pix payments'), findsWidgets);
      expect(find.text('ada@example.com · $_amount'), findsOneWidget);
      expect(find.text('Customer · $_amount'), findsOneWidget);
      expect(find.text('Reference K7M2Q9XA4B'), findsOneWidget);
      expect(find.text('Reference ZZ99ZZ99ZZ'), findsOneWidget);
      expect(find.text('For Pro'), findsNWidgets(2));
      expect(find.textContaining('Waiting since'), findsNWidgets(2));
      expect(find.byKey(const Key('manual-pix-confirm-p-1')), findsOneWidget);
      expect(find.byKey(const Key('manual-pix-reject-p-2')), findsOneWidget);
      expect(find.textContaining('Its checkout has ended'), findsNothing);
    },
  );

  testWidgets(
    'given a payment waiting, when an Admin confirms it, then the API is asked once they agree and it leaves the list',
    (tester) async {
      final harness = _Harness(role: 'Admin')
        ..answers(
          'p-1',
          'confirm',
          200,
          payment: _payment(
            id: 'p-1',
            state: 'Succeeded',
            checkoutState: 'Paid',
          ),
        );
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-confirm-p-1');
      final asked = find.text('Confirm this payment?').evaluate().length;
      final warned = find
          .textContaining('with the reference K7M2Q9XA4B in your bank account')
          .evaluate()
          .length;
      final before = harness.posts().length;
      await _tap(tester, 'manual-pix-confirm-yes');

      expect((asked, warned, before), (1, 1, 0));
      expect(harness.posts().single.path, '$_api/p-1/confirm');
      expect(find.text('Payment confirmed.'), findsOneWidget);
      expect(find.byKey(const Key('manual-pix-payment-p-1')), findsNothing);
      expect(find.byKey(const Key('manual-pix-payment-p-2')), findsOneWidget);
      expect(find.byKey(const Key('manual-pix-return')), findsNothing);
    },
  );

  testWidgets(
    'given the confirmation dialog, when the member cancels, then nothing is sent',
    (tester) async {
      final harness = _Harness();
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-confirm-p-1');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(harness.posts(), isEmpty);
      expect(find.byKey(const Key('manual-pix-payment-p-1')), findsOneWidget);
    },
  );

  testWidgets(
    'given a payment whose money did not arrive, when an Owner rejects it, then the API is asked and it leaves the list',
    (tester) async {
      final harness = _Harness()
        ..answers(
          'p-2',
          'reject',
          200,
          payment: _payment(
            id: 'p-2',
            state: 'Failed',
            checkoutState: 'Failed',
          ),
        );
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-reject-p-2');
      final asked = find.text('Reject this payment?').evaluate().length;
      await _tap(tester, 'manual-pix-reject-yes');

      expect(asked, 1);
      expect(harness.posts().single.path, '$_api/p-2/reject');
      expect(find.text('Payment rejected.'), findsOneWidget);
      expect(find.byKey(const Key('manual-pix-payment-p-2')), findsNothing);
    },
  );

  testWidgets(
    'given a Viewer, when they open the payments, then they read them and cannot confirm or reject',
    (tester) async {
      final harness = _Harness(role: 'Viewer');

      await harness.pump(tester);

      expect(find.text('ada@example.com · $_amount'), findsOneWidget);
      expect(
        find.text('Only Owners and Admins can confirm or reject payments.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('manual-pix-confirm-p-1')), findsNothing);
      expect(find.byKey(const Key('manual-pix-reject-p-1')), findsNothing);
    },
  );

  testWidgets(
    'given a suspended seller, when its Owner opens the payments, then they read them and cannot confirm or reject',
    (tester) async {
      final harness = _Harness(state: 'Suspended');

      await harness.pump(tester);

      expect(find.text('ada@example.com · $_amount'), findsOneWidget);
      expect(find.textContaining('suspended'), findsOneWidget);
      expect(find.byKey(const Key('manual-pix-confirm-p-1')), findsNothing);
    },
  );

  testWidgets(
    'given a payment someone else answered first, when confirmed, then the member is told and the list is read again',
    (tester) async {
      final harness = _Harness()
        ..answers(
          'p-1',
          'confirm',
          409,
          errors: [
            'This manual Pix payment was already confirmed or rejected.',
          ],
        );
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-confirm-p-1');
      await _tap(tester, 'manual-pix-confirm-yes');

      expect(
        find.textContaining('already confirmed or rejected, or changed'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('manual-pix-payment-p-1')), findsNothing);
      expect(find.byKey(const Key('manual-pix-return')), findsNothing);
    },
  );

  testWidgets(
    'given a payment that is no longer the seller\'s, when rejected, then the member is told and the list is read again',
    (tester) async {
      final harness = _Harness()
        ..answers(
          'p-1',
          'reject',
          404,
          errors: ['No manual Pix payment of this seller has that identifier.'],
        );
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-reject-p-1');
      await _tap(tester, 'manual-pix-reject-yes');

      expect(
        find.textContaining('already confirmed or rejected, or changed'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('manual-pix-payment-p-1')), findsNothing);
    },
  );

  testWidgets(
    'given a member the API refuses, when they confirm, then they are told and the payment stays',
    (tester) async {
      final harness = _Harness()
        ..answers(
          'p-1',
          'confirm',
          403,
          errors: ['Your role does not allow this.'],
        );
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-confirm-p-1');
      await _tap(tester, 'manual-pix-confirm-yes');

      expect(
        find.text("You can't confirm or reject payments now."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('manual-pix-payment-p-1')), findsOneWidget);
    },
  );

  testWidgets(
    'given a payment whose checkout ended, when it is confirmed, then the page says to return the money outside Moneta',
    (tester) async {
      final harness =
          _Harness(
            payments: [_payment(id: 'p-9', checkoutState: 'Expired')],
          )..answers(
            'p-9',
            'confirm',
            200,
            payment: _payment(
              id: 'p-9',
              state: 'Succeeded',
              checkoutState: 'Expired',
              returnOutsideMoneta: true,
            ),
          );
      await harness.pump(tester);
      final noted = find
          .byKey(const Key('manual-pix-ended-p-9'))
          .evaluate()
          .length;

      await _tap(tester, 'manual-pix-confirm-p-9');
      final warned = find
          .textContaining('confirming it starts nothing')
          .evaluate()
          .length;
      await _tap(tester, 'manual-pix-confirm-yes');

      expect((noted, warned), (1, 1));
      expect(find.byKey(const Key('manual-pix-return')), findsOneWidget);
      expect(
        find.textContaining(
          'Return $_amount to ada@example.com yourself, through your bank',
        ),
        findsOneWidget,
      );
      expect(find.text('Payment confirmed.'), findsNothing);
      expect(find.text('No manual Pix payment is waiting.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the API is down, when a member confirms, then they are told and the payment stays',
    (tester) async {
      final harness = _Harness();
      harness.api.on('POST $_api/p-1/confirm', const FakeResponse(500));
      await harness.pump(tester);

      await _tap(tester, 'manual-pix-confirm-p-1');
      await _tap(tester, 'manual-pix-confirm-yes');

      expect(
        find.text('Moneta is unavailable right now. Try again later.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('manual-pix-payment-p-1')), findsOneWidget);
    },
  );

  testWidgets(
    'given no payment waiting or more than the list holds, when opened, then the page says so',
    (tester) async {
      await _Harness(payments: const []).pump(tester);
      expect(find.text('No manual Pix payment is waiting.'), findsOneWidget);

      await _Harness(more: true).pump(tester);
      expect(
        find.text('Only the 200 payments waiting longest are shown.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the page in Portuguese, when opened, then it reads in Portuguese',
    (tester) async {
      final harness = _Harness();

      await pumpApp(
        tester,
        harness.api,
        at: _page,
        session: testSession(role: SessionRole.member),
        locale: const Locale('pt', 'BR'),
      );

      expect(find.text('Pagamentos por Pix manual'), findsWidgets);
      expect(find.text('Referência K7M2Q9XA4B'), findsOneWidget);
      expect(find.text('Confirmar'), findsNWidgets(2));
      expect(find.text('Rejeitar'), findsNWidgets(2));
    },
  );

  testWidgets(
    'given the seller home, when a member opens manual Pix payments, then the page shows',
    (tester) async {
      final harness = _Harness();
      await harness.pump(tester, at: '/sellers/$_seller');

      await _tap(tester, 'open-manual-pix-payments');

      expect(find.text('ada@example.com · $_amount'), findsOneWidget);
    },
  );
}
