import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/widgets/notice.dart';

import '../support/fake_api.dart';
import '../support/pump_app.dart';

// How the dialogs fit the window: from a medium window up each is the dialog it was; on a phone a confirmation is a
// bottom sheet and a form a full-screen form, with the same titles, fields, buttons, Keys and results.

const _seller = 's-1';
const _sellerApi = '/api/sellers/$_seller';
const _phone = Size(360, 760);
const _desktop = Size(1280, 1600);

Session _member() => testSession(role: SessionRole.member);

FakeApi _sellerFake() => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha', role: 'Owner')],
      }),
    ),
  );

Map<String, Object?> _person(String name, String role) => {
  'id': 'm-$name',
  'identityId': 'i-$name',
  'name': name,
  'email': '${name.toLowerCase()}@example.com',
  'role': role,
  'joinedAt': testNow.toIso8601String(),
};

/// The team, with Vera until she is removed; [removed] counts the removals asked for.
({FakeApi api, List<String> removed}) _teamFake() {
  final removed = <String>[];
  final api = _sellerFake()
    ..route(
      'GET $_sellerApi/members',
      (_) => FakeResponse(
        200,
        envelope({
          'members': [
            _person('Olga', 'Owner'),
            if (removed.isEmpty) _person('Vera', 'Viewer'),
          ],
          'invitations': <Object?>[],
        }),
      ),
    )
    ..route('DELETE $_sellerApi/members/m-Vera', (request) {
      removed.add(request.path);
      return FakeResponse(200, envelope(_person('Vera', 'Viewer')));
    });
  return (api: api, removed: removed);
}

Future<void> _askToRemoveVera(
  WidgetTester tester,
  FakeApi api,
  Size size,
) async {
  await pumpApp(
    tester,
    api,
    at: '/sellers/$_seller/members',
    session: _member(),
    size: size,
  );
  final actions = find.byKey(const Key('member-actions-m-Vera'));
  await tester.ensureVisible(actions);
  await tester.tap(actions);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Remove').last);
  await tester.pumpAndSettle();
}

FakeApi _catalogueFake({FakeResponse? created}) => _sellerFake()
  ..on(
    'GET $_sellerApi/products',
    FakeResponse(200, envelope({'products': <Object?>[]})),
  )
  ..on(
    'POST $_sellerApi/products',
    created ??
        FakeResponse(
          201,
          envelope({
            'id': 'p-1',
            'name': 'Ebook',
            'description': null,
            'kind': 'Plan',
            'archivedAt': null,
          }),
        ),
  );

Future<void> _openProductForm(
  WidgetTester tester,
  FakeApi api,
  Size size,
) async {
  await pumpApp(
    tester,
    api,
    at: '/sellers/$_seller/catalogue',
    session: _member(),
    size: size,
  );
  await tester.tap(find.byKey(const Key('new-product')));
  await tester.pumpAndSettle();
}

Iterable<FakeRequest> _posts(FakeApi api) =>
    api.requests.where((r) => r.method == 'POST');

Map<String, Object?> _card(String id, String last4) => {
  'id': id,
  'kind': 'Card',
  'cardBrand': 'visa',
  'cardLast4': last4,
  'cardExpiry': '2030-12',
  'state': 'Usable',
};

FakeApi _overdueFake() => FakeApi()
  ..on(
    'GET /api/customer-area/subscriptions',
    FakeResponse(
      200,
      envelope([
        {
          'id': 's-1',
          'state': 'PastDue',
          'productName': 'Pro',
          'priceId': 'p-1',
          'currency': 'BRL',
          'unitAmount': 5000,
          'interval': 'Monthly',
          'perSeat': false,
          'quantity': 1,
          'couponCode': null,
          'currentPeriodStart': '2027-03-10T12:00:00Z',
          'currentPeriodEnd': '2027-04-10T12:00:00Z',
          'trialEnd': null,
          'cancelAtPeriodEnd': false,
          'canceledAt': null,
          'suspendedAt': null,
          'nextChargeAt': null,
          'nextChargeAmount': null,
          'scheduledChange': null,
          'defaultMethod': _card('m-1', '4242'),
          'backupMethod': _card('m-2', '1881'),
        },
      ]),
    ),
  )
  ..on(
    'GET /api/customer-area/bills',
    FakeResponse(
      200,
      envelope([
        {
          'id': 'b-1',
          'subscriptionId': 's-1',
          'reason': 'Renewal',
          'currency': 'BRL',
          'total': 5000,
          'dueAt': '2027-04-10T12:00:00Z',
          'state': 'Open',
          'paidAt': null,
          'periodStart': '2027-04-10T12:00:00Z',
          'periodEnd': '2027-05-10T12:00:00Z',
          'lines': <Object?>[],
          'payments': <Object?>[],
          'payable': true,
        },
      ]),
    ),
  )
  ..on(
    'GET /api/customer-area/details',
    FakeResponse(
      200,
      envelope({
        'name': 'Ada',
        'email': 'ada@example.com',
        'billingCountry': 'BR',
        'taxNumber': null,
      }),
    ),
  )
  ..on(
    'POST /api/customer-area/bills/b-1/payments',
    FakeResponse(
      200,
      envelope({
        'bill': {
          'id': 'b-1',
          'state': 'Paid',
          'payable': false,
          'sellerName': 'Shop',
          'productName': 'Pro',
          'subscriptionState': 'Active',
          'currency': 'BRL',
          'total': 5000,
          'dueAt': '2027-04-10T12:00:00Z',
          'periodStart': '2027-04-10T12:00:00Z',
          'periodEnd': '2027-05-10T12:00:00Z',
          'lines': <Object?>[],
        },
        'cardEntry': null,
        'customerAction': null,
      }),
    ),
  );

Future<void> _openPayOptions(WidgetTester tester, Size size) async {
  await pumpApp(
    tester,
    _overdueFake(),
    at: '/customer-area',
    customerStore: MemoryCustomerSessionStore(testCustomerSession()),
    size: size,
  );
  final pay = find.byKey(const Key('customer-bill-pay-b-1'));
  await tester.ensureVisible(pay);
  await tester.tap(pay);
  await tester.pumpAndSettle();
}

const _secret = 'mk_abcdefghijklmnopqrstuvwxyz0123456789ABCDEFG';

FakeApi _integrationsFake() => _sellerFake()
  ..on(
    'GET $_sellerApi/integrations',
    FakeResponse(
      200,
      envelope({
        'integrations': [
          {
            'id': 'i-1',
            'name': 'Heimdall',
            'deletedAt': null,
            'keys': <Object?>[],
            'webhookEndpoint': null,
          },
        ],
      }),
    ),
  )
  ..on(
    'POST $_sellerApi/integrations/i-1/api-keys',
    FakeResponse(
      201,
      envelope({
        'key': {
          'id': 'k-1',
          'prefix': 'mk_abcdefghi',
          'createdAt': '2026-12-01T10:00:00Z',
          'lastUsedAt': null,
          'revokedAt': null,
        },
        'secret': _secret,
      }),
    ),
  );

Future<void> _createKey(WidgetTester tester, Size size) async {
  await pumpApp(
    tester,
    _integrationsFake(),
    at: '/sellers/$_seller/integrations',
    session: _member(),
    size: size,
  );
  final create = find.byKey(const Key('new-key-i-1'));
  await tester.ensureVisible(create);
  await tester.tap(create);
  await tester.pumpAndSettle();
}

void main() {
  group('a confirmation: removing a member', () {
    testWidgets(
      'given a phone, when an Owner asks to remove a member, then a bottom sheet asks with the same texts and buttons, and confirming removes them',
      (tester) async {
        final team = _teamFake();
        await _askToRemoveVera(tester, team.api, _phone);

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(BottomSheet), findsOneWidget);
        final sheet = find.byType(BottomSheet);
        for (final text in [
          'Remove member?',
          'Vera loses access to this seller at once.',
        ]) {
          expect(
            find.descendant(of: sheet, matching: find.text(text)),
            findsOneWidget,
            reason: text,
          );
        }
        expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
        await tester.pumpAndSettle();

        expect(team.removed, hasLength(1));
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text('vera@example.com · Viewer'), findsNothing);
      },
    );

    testWidgets(
      'given a phone, when the Owner taps outside the sheet, then it closes and nobody is removed',
      (tester) async {
        final team = _teamFake();
        await _askToRemoveVera(tester, team.api, _phone);

        await tester.tapAt(const Offset(180, 40));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(team.removed, isEmpty);
        expect(find.text('vera@example.com · Viewer'), findsOneWidget);
      },
    );

    testWidgets(
      'given a desktop, when an Owner asks to remove a member, then it is still a dialog',
      (tester) async {
        final team = _teamFake();
        await _askToRemoveVera(tester, team.api, _desktop);

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
        await tester.pumpAndSettle();

        expect(team.removed, hasLength(1));
      },
    );
  });

  group('a form: the product form', () {
    testWidgets(
      'given a phone, when an Admin opens the product form, then it fills the screen with the same fields and buttons, and saving sends it',
      (tester) async {
        final api = _catalogueFake();
        await _openProductForm(tester, api, _phone);

        expect(find.byType(AlertDialog), findsNothing);
        final dialog = find.byType(Dialog);
        expect(dialog, findsOneWidget);
        expect(tester.getSize(dialog), _phone);
        expect(
          find.descendant(of: dialog, matching: find.text('New product')),
          findsOneWidget,
        );
        for (final key in [
          'product-name',
          'product-description',
          'product-kind-Plan',
          'product-kind-OneOff',
        ]) {
          expect(find.byKey(Key(key)), findsOneWidget, reason: key);
        }
        expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('product-save')),
            matchRoot: true,
            matching: find.byType(FilledButton),
          ),
          findsOneWidget,
        );

        await tester.enterText(find.byKey(const Key('product-name')), 'Ebook');
        await tester.tap(find.byKey(const Key('product-save')));
        await tester.pumpAndSettle();

        expect(_posts(api).single.body, {'name': 'Ebook', 'kind': 'Plan'});
        expect(find.byType(Dialog), findsNothing);
      },
    );

    testWidgets(
      'given a phone, when the API refuses the product, then the form says why in a notice and stays open',
      (tester) async {
        final api = _catalogueFake(
          created: FakeResponse(
            400,
            envelope(null, errors: ['Name must be at most 200 characters.']),
          ),
        );
        await _openProductForm(tester, api, _phone);

        await tester.enterText(find.byKey(const Key('product-name')), 'Long');
        await tester.tap(find.byKey(const Key('product-save')));
        await tester.pumpAndSettle();

        expect(
          find.ancestor(
            of: find.text('Name must be at most 200 characters.'),
            matching: find.byType(Notice),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('product-save')), findsOneWidget);
      },
    );

    testWidgets(
      'given a phone, when the Admin closes the form, then nothing is saved',
      (tester) async {
        final api = _catalogueFake();
        await _openProductForm(tester, api, _phone);

        await tester.enterText(find.byKey(const Key('product-name')), 'Ebook');
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsNothing);
        expect(_posts(api), isEmpty);
      },
    );

    testWidgets(
      'given a desktop, when an Admin opens the product form, then it is still a dialog',
      (tester) async {
        await _openProductForm(tester, _catalogueFake(), _desktop);

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byTooltip('Close'), findsNothing);
      },
    );

    testWidgets(
      'given a window 600 wide, when an Admin opens the product form, then it is a dialog, as Moneta has it medium',
      (tester) async {
        await _openProductForm(tester, _catalogueFake(), const Size(600, 900));

        expect(find.byType(AlertDialog), findsOneWidget);
      },
    );

    testWidgets(
      'given a form being filled in on a phone, when the window widens and narrows again, then what was typed stays and the form stays open',
      (tester) async {
        await _openProductForm(tester, _catalogueFake(), _phone);
        await tester.enterText(find.byKey(const Key('product-name')), 'Ebook');
        await tester.enterText(
          find.byKey(const Key('product-description')),
          'A guide',
        );

        for (final size in [_desktop, _phone]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('product-save')), findsOneWidget);
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: find.byKey(const Key('product-name')),
                    matching: find.byType(EditableText),
                  ),
                )
                .controller
                .text,
            'Ebook',
          );
          expect(find.text('A guide'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'given the on-screen keyboard open on a phone, when the Admin fills the form in, then the field and Save can be reached and tapped',
      (tester) async {
        final api = _catalogueFake();
        await _openProductForm(tester, api, _phone);
        await tester.tap(find.byKey(const Key('product-name')));
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        const keyboardTop = 760.0 - 300;
        final name = find.byKey(const Key('product-name'));
        await tester.ensureVisible(name);
        await tester.pumpAndSettle();
        expect(tester.getRect(name).bottom, lessThanOrEqualTo(keyboardTop));
        await tester.enterText(name, 'Ebook');
        final save = find.byKey(const Key('product-save'));
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(tester.getRect(save).bottom, lessThanOrEqualTo(keyboardTop));
        await tester.tap(save);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(_posts(api), hasLength(1));
      },
    );
  });

  group('the options to pay a bill', () {
    testWidgets(
      'given a phone, when the customer pays an overdue bill, then the options are a bottom sheet with the same options, and one pays',
      (tester) async {
        await _openPayOptions(tester, _phone);

        expect(find.byType(SimpleDialog), findsNothing);
        expect(find.byType(BottomSheet), findsOneWidget);
        for (final key in [
          'pay-with-m-1',
          'pay-with-m-2',
          'pay-with-new-card',
        ]) {
          expect(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byKey(Key(key)),
            ),
            findsOneWidget,
            reason: key,
          );
        }
        expect(find.text('Visa · •••• 1881 · 2030-12'), findsOneWidget);
        await tester.tap(find.byKey(const Key('pay-with-m-2')));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(
          find.text('The bill is paid, and your subscription is active again.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'given a desktop, when the customer pays an overdue bill, then the options are still a dialog',
      (tester) async {
        await _openPayOptions(tester, _desktop);

        expect(find.byType(SimpleDialog), findsOneWidget);
        expect(find.byKey(const Key('pay-with-new-card')), findsOneWidget);
      },
    );
  });

  group('a dialog that must be answered: a new API key, shown once', () {
    testWidgets(
      'given a phone, when the key is shown, then it is a bottom sheet that neither a tap outside nor a drag closes',
      (tester) async {
        await _createKey(tester, _phone);

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byType(BottomSheet), findsOneWidget);
        await tester.tapAt(const Offset(180, 40));
        await tester.pumpAndSettle();
        expect(find.text(_secret), findsOneWidget);
        await tester.drag(find.byType(BottomSheet), const Offset(0, 600));
        await tester.pumpAndSettle();
        expect(find.text(_secret), findsOneWidget);

        await tester.tap(find.byKey(const Key('key-done')));
        await tester.pumpAndSettle();
        expect(find.text(_secret), findsNothing);
      },
    );

    testWidgets(
      'given a desktop, when the key is shown, then it is a dialog a tap outside does not close',
      (tester) async {
        await _createKey(tester, _desktop);

        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.text(_secret), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text(_secret), findsOneWidget);
      },
    );
  });
}
