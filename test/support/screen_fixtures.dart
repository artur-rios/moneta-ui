// The screens the screenshot harness (`tool/screenshots/capture_test.dart`)
// draws and `test/app/compact_screens_test.dart` checks at a phone's width:
// each with the stubbed API and the address it is reached at.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/l10n/app_localizations.dart';
import 'package:moneta_ui/features/checkout/data/api_checkout_repository.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/shared/session/session.dart';

import 'fake_api.dart';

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

Override get placeholderCardFields =>
    cardFieldsProvider.overrideWithValue((company) => _PlaceholderCardFields());

// Checkout ------------------------------------------------------------------

Map<String, Object?> _checkout({
  String state = 'Open',
  String? currency,
  int? trialDays,
  bool pixOffered = false,
  bool pix = false,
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
  'manualPixOffered': pixOffered,
  // A code as long as a seller's longest key, name and city make it.
  'manualPix': pix
      ? {
          'code':
              '00020126580014br.gov.bcb.pix0136123e4567-e12b-12d1-a456-426655440000'
              '520400005303986540549.905802BR5925Alpha Studio Comercio Ltd'
              '6015Sao Bernardo do62140510K7M2Q9XA4B6304ABCD',
          'reference': 'K7M2Q9XA4B',
          'amount': 4990,
        }
      : null,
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

/// A long address, as some customers have: 48 characters, which a phone's row must show whole.
const _longEmail = 'ada.lovelace.analytical.engines@example-mail.com';

Map<String, Object?> _customer(
  String id,
  String name, {
  String? reference,
  String? email,
}) => {
  'id': id,
  'email': email ?? '${name.toLowerCase().split(' ').first}@example.com',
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
        _customer(
          'c-1',
          'Ada Lovelace',
          reference: 'user-42',
          email: _longEmail,
        ),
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
        ..._customer(
          'c-1',
          'Ada Lovelace',
          reference: 'user-42',
          email: _longEmail,
        ),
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
              // A long address, as a real endpoint's path can be.
              'url': 'https://heimdall.example.com/webhooks/moneta/production/events/v2',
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
          _person(
            'Mario',
            'mario.rossi.accounts-payable@alphastudio.example',
            'Admin',
          ),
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
class Screen {
  const Screen(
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

/// The main screens, in the harness's main set.
final List<Screen> mainScreens = <Screen>[
  Screen(
    'checkout-details',
    () => _checkoutApiFake(_checkout()),
    at: '/checkout/$_checkoutId',
  ),
  Screen(
    'checkout-pay',
    () => _checkoutApiFake(_checkout(currency: 'BRL', trialDays: 14)),
    at: '/checkout/$_checkoutId',
    act: _payByCard,
  ),
  Screen(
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
  Screen(
    'checkout-pix-offered',
    () => _checkoutApiFake(_checkout(currency: 'BRL', pixOffered: true)),
    at: '/checkout/$_checkoutId',
  ),
  Screen(
    'checkout-pix',
    () => _checkoutApiFake(
      _checkout(state: 'Processing', currency: 'BRL', pix: true),
    ),
    at: '/checkout/$_checkoutId',
  ),
  Screen(
    'checkout-paid',
    () => _checkoutApiFake(_checkout(state: 'Paid', currency: 'BRL')),
    at: '/checkout/$_checkoutId',
  ),
  Screen(
    'bill',
    () => FakeApi()
      ..on(
        'GET $_billApi',
        FakeResponse(200, envelope({'bill': _overdueBill()})),
      ),
    at: '/bills/$_billId',
  ),
  const Screen(
    'customer-area',
    _customerAreaApi,
    at: '/customer-area',
    customer: true,
  ),
  const Screen('sign-in', FakeApi.new, at: '/sign-in'),
  Screen(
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
  Screen(
    'seller-home',
    _sellerFake,
    at: '/sellers/$_seller',
    session: _member(),
  ),
  Screen(
    'customers',
    _customersFake,
    at: '/sellers/$_seller/customers',
    session: _member(),
  ),
  Screen(
    'customer',
    _customersFake,
    at: '/sellers/$_seller/customers/c-1',
    session: _member(),
  ),
  Screen(
    'catalogue',
    _catalogueFake,
    at: '/sellers/$_seller/catalogue',
    session: _member(),
  ),
  Screen(
    'integrations',
    _integrationsFake,
    at: '/sellers/$_seller/integrations',
    session: _member(),
  ),
  Screen(
    'team',
    _teamFake,
    at: '/sellers/$_seller/members',
    session: _member(),
  ),
  Screen(
    'team-dialog',
    _teamFake,
    at: '/sellers/$_seller/members',
    session: _member(),
    act: (tester) async {
      final invitation = find.byKey(const Key('team-invitation-inv-1'));
      // "Revoke" in the page's language.
      final revoke = AppLocalizations.of(tester.element(invitation)).revoke;
      await _tap(
        tester,
        find.descendant(of: invitation, matching: find.text(revoke)),
      );
    },
  ),
  Screen(
    'reports',
    _reportsFake,
    at: '/sellers/$_seller/reports',
    session: _member(),
  ),
];

// The other seller pages --------------------------------------------------

FakeApi _settingsFake() => _sellerFake()
  ..on(
    'GET $_sellerApi/settings',
    FakeResponse(
      200,
      envelope({
        'name': 'Alpha Studio',
        'country': 'BR',
        'taxNumber': '11222333000181',
        'suspensionDays': 30,
        'retentionYears': 5,
        'customerCouponCodes': false,
        'invoicesOn': false,
      }),
    ),
  );

FakeApi _paymentAccountsFake() => _sellerFake()
  ..on(
    'GET /api/payment-companies',
    FakeResponse(
      200,
      envelope({
        'companies': [
          {
            'company': 'stripe',
            'fields': [
              {'name': 'api_key', 'label': 'Secret key', 'secret': true},
              {
                'name': 'publishable_key',
                'label': 'Publishable key',
                'secret': false,
              },
            ],
          },
        ],
      }),
    ),
  )
  ..on(
    'GET $_sellerApi/payment-accounts',
    FakeResponse(
      200,
      envelope({
        'accounts': [
          {
            'id': 'a-1',
            'company': 'stripe',
            'state': 'Active',
            'methods': ['Card'],
            'currencies': ['BRL', 'USD'],
            'credentials': [
              {
                'name': 'api_key',
                'label': 'Secret key',
                'secret': true,
                'shown': '4242',
              },
              {
                'name': 'publishable_key',
                'label': 'Publishable key',
                'secret': false,
                'shown': 'pk_test_abc',
              },
            ],
            'notificationAddress':
                'https://moneta-api.example.com/webhooks/stripe/a-1',
            'connectedAt': '2026-12-13T12:00:00Z',
          },
        ],
      }),
    ),
  );

Map<String, Object?> _coupon(
  String id,
  String code, {
  num? percentOff = 10,
  int? amountOff,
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
  'currency': amountOff == null ? null : 'BRL',
  'duration': duration,
  'durationPeriods': periods,
  'expiresAt': null,
  'maxUses': maxUses,
  'uses': uses,
  'archivedAt': archivedAt,
  'products': products,
};

FakeApi _couponsFake() => _catalogueFake()
  ..on(
    'GET $_sellerApi/coupons',
    FakeResponse(
      200,
      envelope({
        'coupons': [
          _coupon('c-1', 'SAVE10', uses: 3),
          _coupon(
            'c-2',
            'LAUNCH',
            percentOff: null,
            amountOff: 1000,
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

Map<String, Object?> _dispute(
  String id, {
  String state = 'Open',
  String? email = 'ada@example.com',
  String? answerBy,
}) => {
  'id': id,
  'paymentId': 'p-$id',
  'billId': 'b-$id',
  'customerEmail': email,
  'customerName': email == null ? null : 'Ada Lovelace',
  'amount': 4990,
  'currency': 'BRL',
  'reason': null,
  'answerBy': answerBy,
  'state': state,
  'companyUrl': 'https://dashboard.stripe.com/disputes/du_$id',
  'openedAt': '2026-12-12T10:00:00Z',
  'closedAt': state == 'Open' ? null : '2026-12-14T10:00:00Z',
};

FakeApi _disputesFake() => _sellerFake(role: 'Viewer')
  ..on(
    'GET $_sellerApi/disputes',
    FakeResponse(
      200,
      envelope({
        'disputes': [
          _dispute('d-1', answerBy: '2026-12-30T00:00:00Z'),
          _dispute('d-2', email: null),
          _dispute('d-3', state: 'Lost', email: 'grace@example.com'),
        ],
        'more': false,
      }),
    ),
  );

Map<String, Object?> _manualPixPayment(
  String id, {
  String? email = 'ada@example.com',
  String checkoutState = 'Processing',
}) => {
  'id': id,
  'amount': 4990,
  'currency': 'BRL',
  'reference': 'K7M2Q9XA4B',
  'state': 'Pending',
  'createdAt': '2026-12-12T10:00:00Z',
  'settledAt': null,
  'customerId': 'c-$id',
  'customerName': email == null ? null : 'Ada Lovelace',
  'customerEmail': email,
  'productName': 'Pro plan',
  'checkoutState': checkoutState,
  'checkoutExpiresAt': '2026-12-14T12:00:00Z',
  'returnOutsideMoneta': false,
};

FakeApi _manualPixPaymentsFake() => _sellerFake()
  ..on(
    'GET $_sellerApi/manual-pix-payments',
    FakeResponse(
      200,
      envelope({
        'payments': [
          _manualPixPayment('m-1', email: _longEmail),
          _manualPixPayment('m-2', email: null, checkoutState: 'Expired'),
        ],
        'more': true,
      }),
    ),
  );

Map<String, Object?> _change(
  String id,
  String kind, {
  String? name = 'Ada Lovelace',
}) => {
  'at': '2026-12-12T10:00:00Z',
  'actor': 'i-$id',
  'actorName': name,
  'actorEmail': name == null ? null : 'ada@example.com',
  'recordKind': kind,
  'recordId': id,
  'before': '{"code":"OLD"}',
  'after': '{"code":"NEW"}',
};

FakeApi _historyFake() => _sellerFake(role: 'Viewer')
  ..on(
    'GET $_sellerApi/history',
    FakeResponse(
      200,
      envelope({
        'entries': [
          _change('r-1', 'Coupon'),
          _change('r-2', 'SellerState', name: null),
        ],
        'more': false,
      }),
    ),
  );

Map<String, Object?> _delivery(
  String id, {
  String type = 'checkout.paid',
  String state = 'Delivered',
  int attempts = 1,
  int status = 200,
  String? nextAttemptAt,
}) => {
  'id': id,
  'eventId': 'e-$id',
  'eventType': type,
  'state': state,
  'attempts': attempts,
  'createdAt': '2026-12-13T10:00:00Z',
  'lastAttemptAt': '2026-12-13T10:00:01Z',
  'lastStatusCode': status,
  'lastDurationMs': 120,
  'nextAttemptAt': nextAttemptAt,
};

FakeApi _deliveriesFake() => _integrationsFake()
  ..on(
    'GET $_sellerApi/integrations/i-1/deliveries',
    FakeResponse(
      200,
      envelope({
        'deliveries': [
          _delivery(
            'd-2',
            type: 'subscription.created',
            state: 'Pending',
            attempts: 2,
            status: 503,
            nextAttemptAt: '2026-12-13T10:06:00Z',
          ),
          _delivery('d-1'),
        ],
      }),
    ),
  );

Map<String, Object?> _platformPage(List<Map<String, Object?>> items) => {
  ...envelope(items),
  'pageNumber': 1,
  'pageSize': 100,
  'totalItems': items.length,
  'totalPages': 1,
  'hasNextPage': false,
};

Map<String, Object?> _sellerInvitation(
  String id,
  String email, {
  String state = 'Open',
  String heimdall = 'Sent',
  String? emailState = 'Sent',
}) => {
  'id': id,
  'email': email,
  'state': state,
  'heimdallResult': heimdall,
  'emailState': emailState,
  'createdAt': testNow.toIso8601String(),
  'expiresAt': '2026-12-20T12:00:00Z',
};

FakeApi _sellerInvitationsFake() => FakeApi()
  ..on(
    'GET /api/platform/seller-invitations',
    FakeResponse(
      200,
      _platformPage([
        _sellerInvitation('a', 'open@example.com', emailState: 'Pending'),
        _sellerInvitation(
          'b',
          'known@example.com',
          heimdall: 'AlreadyRegistered',
        ),
        _sellerInvitation('c', 'used@example.com', state: 'Accepted'),
        _sellerInvitation(
          'd',
          'lost@example.com',
          state: 'Expired',
          emailState: 'GivenUp',
        ),
      ]),
    ),
  );

Map<String, Object?> _platformSeller(
  String id,
  String name, {
  String state = 'Active',
  int members = 1,
}) => {
  'id': id,
  'name': name,
  'country': 'BR',
  'state': state,
  'createdAt': '2026-11-02T12:00:00Z',
  'members': members,
};

FakeApi _platformSellersFake() => FakeApi()
  ..on(
    'GET /api/platform/sellers',
    FakeResponse(
      200,
      _platformPage([
        _platformSeller('a', 'Alpha Studio', members: 3),
        _platformSeller('z', 'Zeta Books', state: 'Suspended'),
      ]),
    ),
  );

/// Seven more of the seller's pages, the two platform pages and the product form, in the harness's extra set.
final List<Screen> extraScreens = <Screen>[
  Screen(
    'settings',
    _settingsFake,
    at: '/sellers/$_seller/settings',
    session: _member(),
  ),
  Screen(
    'payment-accounts',
    _paymentAccountsFake,
    at: '/sellers/$_seller/payment-accounts',
    session: _member(),
  ),
  Screen(
    'coupons',
    _couponsFake,
    at: '/sellers/$_seller/coupons',
    session: _member(),
  ),
  Screen(
    'disputes',
    _disputesFake,
    at: '/sellers/$_seller/disputes',
    session: _member(),
  ),
  Screen(
    'manual-pix-payments',
    _manualPixPaymentsFake,
    at: '/sellers/$_seller/manual-pix-payments',
    session: _member(),
  ),
  Screen(
    'history',
    _historyFake,
    at: '/sellers/$_seller/history',
    session: _member(),
  ),
  Screen(
    'deliveries',
    _deliveriesFake,
    at: '/sellers/$_seller/integrations/i-1/deliveries',
    session: _member(),
  ),
  Screen(
    'seller-invitations',
    _sellerInvitationsFake,
    at: '/platform/seller-invitations',
    session: testSession(),
  ),
  Screen(
    'platform-sellers',
    _platformSellersFake,
    at: '/platform/sellers',
    session: testSession(),
  ),
  // A form dialog: full screen on a phone, a dialog from a medium window up.
  Screen(
    'product-dialog',
    _catalogueFake,
    at: '/sellers/$_seller/catalogue',
    session: _member(),
    act: (tester) => _tap(tester, find.byKey(const Key('new-product'))),
  ),
];
