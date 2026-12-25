// Captures the application's main screens, in both themes and three window
// sizes, as PNG files:
//
//   flutter test tool/screenshots/capture_test.dart --dart-define=SHOTS=before
//
// The files are written to `build/screenshots/<SHOTS>/` (see `capture`), and
// whatever a screen throws while it is drawn is listed in `exceptions.txt`
// there. It lives outside `test/` on purpose: the normal run does not pick it
// up, and it asserts nothing about the look.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/checkout/data/api_checkout_repository.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../test/support/fake_api.dart';
import '../../test/support/pump_app.dart';
import 'screenshot_support.dart';

const List<Size> _sizes = <Size>[
  Size(360, 760),
  Size(768, 1024),
  Size(1440, 900),
];

const List<(String, Brightness)> _themes = <(String, Brightness)>[
  ('light', Brightness.light),
  ('dark', Brightness.dark),
];

const _seller = 's-1';
const _sellerApi = '/api/sellers/$_seller';
const _checkoutId = 'c0ffee00-0000-4000-8000-000000000001';
const _checkoutApi = '/api/checkouts/$_checkoutId';
const _billId = 'b0ffee00-0000-4000-8000-000000000001';
const _billApi = '/api/bills/$_billId';

Session _member() => testSession(role: SessionRole.member);

/// The card fields the real page loads from Stripe, stood in for by a box of
/// the same height with an outline and a label, so the page has its real
/// height and the placeholder is recognisable in a picture.
class _PlaceholderCardFields implements CardFields {
  @override
  Widget view(CardEntry entry, String languageCode) => Builder(
    builder: (context) => Container(
      height: 320,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: const Text("Stripe's card fields"),
    ),
  );

  @override
  Future<String> tokenize() async => 'ctoken';

  @override
  Future<void> handleCustomerAction(String action) async {}

  @override
  void dispose() {}
}

Override get _cardFields =>
    cardFieldsProvider.overrideWithValue((company) => _PlaceholderCardFields());

// Checkout ------------------------------------------------------------------

Map<String, Object?> _checkout({
  String state = 'Open',
  String? currency,
  int? trialDays,
}) => {
  'id': _checkoutId,
  'state': state,
  'sellerName': 'Alpha Studio',
  'sellerSuspended': false,
  'productName': 'Pro plan',
  'productDescription': 'Unlimited projects, priority support and reports.',
  'productKind': 'Plan',
  'interval': 'Monthly',
  'trialDays': trialDays,
  'perSeat': false,
  'quantity': 1,
  'amounts': [
    {'currency': 'BRL', 'amount': 4990},
    {'currency': 'USD', 'amount': 990},
  ],
  'couponCode': null,
  'currency': currency,
  'subtotal': currency == null ? null : 4990,
  'discount': currency == null ? null : 0,
  'total': currency == null ? null : 4990,
  'email': currency == null ? null : 'ada@example.com',
  'emailFixed': false,
  'emailCodeSent': false,
  'emailCodeTriesLeft': null,
  'customerName': currency == null ? null : 'Ada Lovelace',
  'billingCountry': currency == null ? null : 'BR',
  'taxNumberRequired': false,
  'couponCodesAllowed': true,
  'methods': currency == null ? <String>[] : ['Card'],
  'failureCode': null,
  'successUrl': 'https://app.example.com/ok',
  'cancelUrl': 'https://app.example.com/back',
  'expiresAt': '2026-12-14T12:00:00Z',
};

Map<String, Object?> _checkoutAnswer(
  Map<String, Object?> view, {
  bool entry = false,
  List<String> errors = const [],
}) => envelope({
  'checkout': view,
  'cardEntry': entry
      ? {
          'company': 'stripe',
          'clientKey': 'pk_test_1',
          'clientData': {
            'mode': 'payment',
            'currency': 'brl',
            'amount': '4990',
          },
          'mode': 'PayAndSave',
          'amount': 4990,
          'currency': 'BRL',
        }
      : null,
  'customerAction': null,
}, errors: errors);

FakeApi _checkoutApiFake(Map<String, Object?> view) => FakeApi()
  ..on('GET $_checkoutApi', FakeResponse(200, envelope({'checkout': view})))
  ..on(
    'POST $_checkoutApi/card-entry',
    FakeResponse(200, _checkoutAnswer(view, entry: true)),
  );

// Bill ----------------------------------------------------------------------

Map<String, Object?> _overdueBill() => {
  'id': _billId,
  'state': 'Open',
  'payable': true,
  'sellerName': 'Alpha Studio',
  'productName': 'Pro plan',
  'subscriptionState': 'PastDue',
  'currency': 'BRL',
  'total': 4990,
  'dueAt': '2026-12-01T12:00:00Z',
  'periodStart': '2026-12-01T12:00:00Z',
  'periodEnd': '2027-01-01T12:00:00Z',
  'lines': [
    {'description': 'Pro plan', 'quantity': 1, 'amount': 4990},
  ],
};

// Customer area -------------------------------------------------------------

Map<String, Object?> _method(String id, String last4, {String? state}) => {
  'id': id,
  'kind': 'Card',
  'cardBrand': id == 'm-1' ? 'visa' : 'mastercard',
  'cardLast4': last4,
  'cardExpiry': '2030-12',
  'state': state ?? 'Usable',
};

Map<String, Object?> _subscription(
  String id,
  String product,
  int amount, {
  String state = 'Active',
}) => {
  'id': id,
  'state': state,
  'productName': product,
  'priceId': 'p-$id',
  'currency': 'BRL',
  'unitAmount': amount,
  'interval': 'Monthly',
  'perSeat': false,
  'quantity': 1,
  'couponCode': null,
  'currentPeriodStart': '2026-12-01T12:00:00Z',
  'currentPeriodEnd': '2027-01-01T12:00:00Z',
  'trialEnd': null,
  'cancelAtPeriodEnd': false,
  'canceledAt': null,
  'suspendedAt': null,
  'nextChargeAt': '2027-01-01T12:00:00Z',
  'nextChargeAmount': amount,
  'scheduledChange': null,
  'defaultMethod': _method('m-1', '4242'),
  'backupMethod': null,
};

Map<String, Object?> _areaBill(
  String id,
  String state,
  int total,
  String due,
) => {
  'id': id,
  'receiptId': null,
  'receiptNumber': null,
  'subscriptionId': 's-1',
  'reason': 'Renewal',
  'currency': 'BRL',
  'total': total,
  'dueAt': due,
  'state': state,
  'paidAt': state == 'Paid' ? due : null,
  'periodStart': due,
  'periodEnd': due,
  'lines': [
    {'description': 'Pro plan', 'quantity': 1, 'amount': total},
  ],
  'payments': <Object?>[],
};

FakeApi _customerAreaApi() => FakeApi()
  ..on(
    'GET /api/customer-area/subscriptions',
    FakeResponse(
      200,
      envelope([
        _subscription('s-1', 'Pro plan', 4990),
        _subscription('s-2', 'Storage add-on', 1990),
      ]),
    ),
  )
  ..on(
    'GET /api/customer-area/bills',
    FakeResponse(
      200,
      envelope([
        _areaBill('b-1', 'Open', 4990, '2026-12-01T12:00:00Z'),
        _areaBill('b-2', 'Paid', 4990, '2026-11-01T12:00:00Z'),
        _areaBill('b-3', 'Paid', 1990, '2026-10-01T12:00:00Z'),
      ]),
    ),
  )
  ..on(
    'GET /api/customer-area/payment-methods',
    FakeResponse(
      200,
      envelope([_method('m-1', '4242'), _method('m-2', '5454')]),
    ),
  )
  ..on(
    'GET /api/customer-area/details',
    FakeResponse(
      200,
      envelope({
        'name': 'Ada Lovelace',
        'email': 'ada@example.com',
        'billingCountry': 'BR',
        'taxNumber': '52998224725',
      }),
    ),
  );

// Seller area ---------------------------------------------------------------

FakeApi _sellerFake({String role = 'Owner'}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [membership(_seller, 'Alpha Studio', role: role)],
      }),
    ),
  );

Map<String, Object?> _customer(String id, String name, {String? reference}) => {
  'id': id,
  'email': '${name.toLowerCase().split(' ').first}@example.com',
  'name': name,
  'billingCountry': 'BR',
  'reference': reference,
  'createdAt': '2026-12-10T10:00:00Z',
  'deletedAt': null,
};

Map<String, Object?> _payment(String id, int amount) => {
  'id': id,
  'method': 'Card',
  'amount': amount,
  'state': 'Succeeded',
  'failureKind': null,
  'cardBrand': 'visa',
  'cardLast4': '4242',
  'createdAt': '2026-12-10T10:00:00Z',
  'settledAt': '2026-12-10T10:00:01Z',
  'refunds': <Object?>[],
};

Map<String, Object?> _customerBill(String id, String state, int total) => {
  'id': id,
  'subscriptionId': 'sub-1',
  'reason': 'Renewal',
  'currency': 'BRL',
  'total': total,
  'dueAt': '2026-12-10T10:00:00Z',
  'state': state,
  'paidAt': state == 'Paid' ? '2026-12-10T10:00:01Z' : null,
  'lines': <Object?>[],
  'payments': state == 'Paid' ? [_payment('p-$id', total)] : <Object?>[],
  'payable': state != 'Paid',
};

FakeApi _customersFake() => _sellerFake()
  ..on(
    'GET $_sellerApi/customers',
    FakeResponse(
      200,
      envelope([
        _customer('c-1', 'Ada Lovelace', reference: 'user-42'),
        _customer('c-2', 'Grace Hopper'),
        _customer('c-3', 'Alan Turing', reference: 'user-77'),
        _customer('c-4', 'Margaret Hamilton'),
        _customer('c-5', 'Linus Torvalds'),
      ]),
    ),
  )
  ..on(
    'GET $_sellerApi/customers/c-1',
    FakeResponse(
      200,
      envelope({
        ..._customer('c-1', 'Ada Lovelace', reference: 'user-42'),
        'taxNumber': '12345678909',
        'subscriptions': [
          {
            'id': 'sub-1',
            'productName': 'Pro plan',
            'state': 'Active',
            'quantity': 1,
            'currency': 'BRL',
            'cancelAtPeriodEnd': false,
          },
          {
            'id': 'sub-2',
            'productName': 'Storage add-on',
            'state': 'PastDue',
            'quantity': 2,
            'currency': 'BRL',
            'cancelAtPeriodEnd': true,
          },
        ],
        'bills': [
          _customerBill('b-1', 'Paid', 4990),
          _customerBill('b-2', 'Paid', 4990),
          _customerBill('b-3', 'Open', 1990),
        ],
      }),
    ),
  );

Map<String, Object?> _price(
  String id,
  String productId, {
  int? brl = 4990,
  int? usd,
  String? interval = 'Monthly',
  int? trialDays,
  bool perSeat = false,
}) => {
  'id': id,
  'productId': productId,
  'amountBrl': brl,
  'amountUsd': usd,
  'interval': interval,
  'trialDays': trialDays,
  'perSeat': perSeat,
  'usedAt': null,
  'archivedAt': null,
};

FakeApi _catalogueFake() => _sellerFake()
  ..on(
    'GET $_sellerApi/products',
    FakeResponse(
      200,
      envelope({
        'products': [
          {
            'id': 'p-1',
            'name': 'Pro plan',
            'description': 'Unlimited projects',
            'kind': 'Plan',
            'archivedAt': null,
            'prices': [
              _price('pr-1', 'p-1', usd: 990, trialDays: 14),
              _price('pr-2', 'p-1', brl: 49900, interval: 'Yearly'),
              _price('pr-3', 'p-1', brl: 2990, perSeat: true),
            ],
          },
          {
            'id': 'p-2',
            'name': 'Ebook',
            'description': null,
            'kind': 'OneOff',
            'archivedAt': null,
            'prices': [_price('pr-4', 'p-2', brl: 2900, interval: null)],
          },
          {
            'id': 'p-3',
            'name': 'Team plan',
            'description': 'For small teams',
            'kind': 'Plan',
            'archivedAt': null,
            'prices': <Object?>[],
          },
        ],
      }),
    ),
  );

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
            'keys': [
              {
                'id': 'k-1',
                'prefix': 'mk_abcdefghi',
                'createdAt': '2026-12-01T10:00:00Z',
                'lastUsedAt': '2026-12-02T10:00:00Z',
                'revokedAt': null,
              },
              {
                'id': 'k-2',
                'prefix': 'mk_jklmnopqr',
                'createdAt': '2026-12-01T10:00:00Z',
                'lastUsedAt': null,
                'revokedAt': null,
              },
            ],
            'webhookEndpoint': {
              'url': 'https://heimdall.example.com/webhooks/moneta',
              'secretSetAt': '2026-12-01T10:00:00Z',
            },
          },
          {
            'id': 'i-2',
            'name': 'Storefront',
            'deletedAt': null,
            'keys': <Object?>[],
            'webhookEndpoint': null,
          },
        ],
      }),
    ),
  );

Map<String, Object?> _person(String name, String email, String role) => {
  'id': 'm-$name',
  'identityId': 'i-$name',
  'name': name,
  'email': email,
  'role': role,
  'joinedAt': testNow.toIso8601String(),
};

FakeApi _teamFake() => _sellerFake()
  ..on(
    'GET $_sellerApi/members',
    FakeResponse(
      200,
      envelope({
        'members': [
          _person('Olga', 'olga@example.com', 'Owner'),
          _person('Vera', 'vera@example.com', 'Viewer'),
          _person('Mario', 'mario@example.com', 'Admin'),
        ],
        'invitations': [
          {
            'id': 'inv-1',
            'email': 'ada@example.com',
            'role': 'Admin',
            'heimdallResult': 'Sent',
            'emailState': 'Sent',
            'createdAt': testNow.toIso8601String(),
            'expiresAt': DateTime.utc(2026, 12, 20, 12).toIso8601String(),
          },
        ],
      }),
    ),
  );

FakeApi _reportsFake() {
  const api = '$_sellerApi/reports';
  return _sellerFake(role: 'Viewer')
    ..route(
      'GET $api/charged',
      (request) => FakeResponse(
        200,
        envelope({
          'from': '2026-11-14',
          'to': '2026-12-13',
          'by': request.query['by'] ?? 'Day',
          'currencies': [
            {
              'currency': 'BRL',
              'charged': 125000,
              'refunded': 9900,
              'kept': 115100,
              'rows': [
                for (var day = 8; day <= 12; day++)
                  {
                    'period': '2026-12-${day.toString().padLeft(2, '0')}',
                    'charged': 20000 + day * 1000,
                    'refunded': day.isEven ? 4990 : 0,
                    'kept': 20000 + day * 1000 - (day.isEven ? 4990 : 0),
                  },
              ],
            },
          ],
        }),
      ),
    )
    ..on(
      'GET $api/failures',
      FakeResponse(
        200,
        envelope({
          'from': '2026-11-14',
          'to': '2026-12-13',
          'failedPayments': [
            {
              'paymentId': 'p-1',
              'billId': 'b-1',
              'customerId': 'c-1',
              'customerName': 'Ada Lovelace',
              'customerEmail': 'ada@example.com',
              'currency': 'BRL',
              'amount': 4990,
              'failureKind': 'Decline',
              'createdAt': '2026-12-12T10:00:00Z',
            },
          ],
          'subscriptions': [
            {
              'subscriptionId': 'sub-1',
              'customerId': 'c-2',
              'customerName': null,
              'customerEmail': 'grace@example.com',
              'productName': 'Pro plan',
              'state': 'Suspended',
              'currency': 'BRL',
              'currentPeriodEnd': '2026-12-01T10:00:00Z',
              'suspendedAt': '2026-12-11T10:00:00Z',
            },
          ],
        }),
      ),
    )
    ..on(
      'GET $api/due',
      FakeResponse(
        200,
        envelope({
          'from': '2026-12-13',
          'to': '2027-01-11',
          'currencies': [
            {
              'currency': 'BRL',
              'openBills': 4990,
              'renewals': 19960,
              'total': 24950,
            },
          ],
          'bills': [
            {
              'billId': 'b-2',
              'customerId': 'c-1',
              'customerName': 'Ada Lovelace',
              'customerEmail': 'ada@example.com',
              'currency': 'BRL',
              'total': 4990,
              'dueAt': '2026-12-20T10:00:00Z',
            },
          ],
          'renewals': [
            {
              'subscriptionId': 'sub-2',
              'customerId': 'c-3',
              'customerName': 'Alan Turing',
              'customerEmail': 'alan@example.com',
              'productName': 'Pro plan',
              'currency': 'BRL',
              'amount': 4990,
              'renewsAt': '2026-12-25T10:00:00Z',
            },
          ],
        }),
      ),
    );
}

// The screens ---------------------------------------------------------------

/// What a screen needs to be reached and drawn.
class _Screen {
  const _Screen(
    this.name,
    this.api, {
    required this.at,
    this.session,
    this.customer = false,
    this.act,
  });

  final String name;
  final FakeApi Function() api;
  final String at;
  final Session? session;

  /// Whether a customer's session is open (the customer area).
  final bool customer;

  /// What the person does before the shot, once the screen is drawn.
  final Future<void> Function(WidgetTester tester)? act;
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _payByCard(WidgetTester tester) =>
    _tap(tester, find.byKey(const Key('checkout-pay-by-card')));

final List<_Screen> _screens = <_Screen>[
  _Screen(
    'checkout-details',
    () => _checkoutApiFake(_checkout()),
    at: '/checkout/$_checkoutId',
  ),
  _Screen(
    'checkout-pay',
    () => _checkoutApiFake(_checkout(currency: 'BRL', trialDays: 14)),
    at: '/checkout/$_checkoutId',
    act: _payByCard,
  ),
  _Screen(
    'checkout-notice',
    () {
      final view = _checkout(currency: 'BRL');
      return _checkoutApiFake(view)..on(
        'POST $_checkoutApi/payments',
        FakeResponse(
          402,
          _checkoutAnswer(
            _checkout(state: 'Failed', currency: 'BRL'),
            errors: [CheckoutMessages.declined],
          ),
        ),
      );
    },
    at: '/checkout/$_checkoutId',
    act: (tester) async {
      await _payByCard(tester);
      await _tap(tester, find.byKey(const Key('checkout-pay')));
    },
  ),
  _Screen(
    'checkout-paid',
    () => _checkoutApiFake(_checkout(state: 'Paid', currency: 'BRL')),
    at: '/checkout/$_checkoutId',
  ),
  _Screen(
    'bill',
    () => FakeApi()
      ..on(
        'GET $_billApi',
        FakeResponse(200, envelope({'bill': _overdueBill()})),
      ),
    at: '/bills/$_billId',
  ),
  const _Screen(
    'customer-area',
    _customerAreaApi,
    at: '/customer-area',
    customer: true,
  ),
  const _Screen('sign-in', FakeApi.new, at: '/sign-in'),
  _Screen(
    'home',
    () => FakeApi()
      ..on(
        'GET /api/me/sellers',
        FakeResponse(
          200,
          envelope({
            'sellers': [
              membership(_seller, 'Alpha Studio'),
              membership('s-2', 'Zeta Books', role: 'Admin'),
            ],
          }),
        ),
      ),
    at: '/home',
    session: testSession(),
  ),
  _Screen(
    'seller-home',
    _sellerFake,
    at: '/sellers/$_seller',
    session: _member(),
  ),
  _Screen(
    'customers',
    _customersFake,
    at: '/sellers/$_seller/customers',
    session: _member(),
  ),
  _Screen(
    'customer',
    _customersFake,
    at: '/sellers/$_seller/customers/c-1',
    session: _member(),
  ),
  _Screen(
    'catalogue',
    _catalogueFake,
    at: '/sellers/$_seller/catalogue',
    session: _member(),
  ),
  _Screen(
    'integrations',
    _integrationsFake,
    at: '/sellers/$_seller/integrations',
    session: _member(),
  ),
  _Screen(
    'team',
    _teamFake,
    at: '/sellers/$_seller/members',
    session: _member(),
  ),
  _Screen(
    'team-dialog',
    _teamFake,
    at: '/sellers/$_seller/members',
    session: _member(),
    act: (tester) async {
      await _tap(
        tester,
        find.descendant(
          of: find.byKey(const Key('team-invitation-inv-1')),
          matching: find.text('Revoke'),
        ),
      );
    },
  ),
  _Screen(
    'reports',
    _reportsFake,
    at: '/sellers/$_seller/reports',
    session: _member(),
  ),
];

void main() {
  setUpAll(() async {
    // The debug banner is not part of what the app looks like.
    WidgetsApp.debugAllowBannerOverride = false;
    await loadScreenshotFonts();
    clearRecordedExceptions();
  });
  tearDownAll(reportRecordedExceptions);

  for (final screen in _screens) {
    for (final (themeName, brightness) in _themes) {
      for (final size in _sizes) {
        testWidgets('${screen.name} $themeName ${size.width.round()}', (
          tester,
        ) async {
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );

          await pumpApp(
            tester,
            screen.api(),
            at: screen.at,
            session: screen.session,
            customerStore: screen.customer
                ? MemoryCustomerSessionStore(testCustomerSession())
                : null,
            overrides: [_cardFields],
            size: size,
          );
          await screen.act?.call(tester);

          recordExceptions(tester, screen.name);
          await capture(tester, screen.name);
        });
      }
    }
  }
}
