import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/checkout/data/api_checkout_repository.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/features/checkout/presentation/checkout_screen.dart';
import 'package:moneta_ui/shared/leave.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _id = 'c0ffee00-0000-4000-8000-000000000001';
const _api = '/api/checkouts/$_id';
const _page = '/checkout/$_id';

/// A manual Pix payment's code, as the API builds it (UC-24 step 3).
const _pixCode =
    '00020126330014br.gov.bcb.pix01115299822472552040000530398654051'
    '0.005802BR5914Jose Conceicao6009Sao Paulo62140510K7M2Q9XA4B6304ABCD';

/// The checkout as the API shows it: a monthly plan, R$ 10,00 or US$ 3.00, before or after the customer's details.
Map<String, Object?> _view({
  String state = 'Open',
  String? currency,
  int total = 1000,
  int discount = 0,
  String? coupon,
  bool couponCodesAllowed = false,
  bool suspended = false,
  int? trialDays,
  String? email,
  bool emailFixed = false,
  bool emailCodeSent = false,
  int? emailCodeTriesLeft,
  bool card = true,
  bool pixOffered = false,
  bool pix = false,
  String? failureCode,
}) => {
  'id': _id,
  'state': state,
  'sellerName': 'Alpha',
  'sellerSuspended': suspended,
  'productName': 'Pro',
  'productDescription': 'The pro plan',
  'productKind': 'Plan',
  'interval': 'Monthly',
  'trialDays': trialDays,
  'perSeat': false,
  'quantity': 1,
  'amounts': [
    {'currency': 'BRL', 'amount': 1000},
    {'currency': 'USD', 'amount': 300},
  ],
  'couponCode': coupon,
  'currency': currency,
  'subtotal': currency == null ? null : total + discount,
  'discount': currency == null ? null : discount,
  'total': currency == null ? null : total,
  'email': email ?? (currency == null ? null : 'ada@example.com'),
  'emailFixed': emailFixed,
  'emailCodeSent': emailCodeSent,
  'emailCodeTriesLeft': emailCodeTriesLeft,
  'customerName': currency == null ? null : 'Ada Lovelace',
  'billingCountry': currency == null ? null : (currency == 'BRL' ? 'BR' : 'US'),
  'taxNumberRequired': false,
  'couponCodesAllowed': couponCodesAllowed,
  'methods': currency == null || !card ? <String>[] : ['Card'],
  'failureCode': failureCode,
  'manualPixOffered': pixOffered,
  'manualPix': pix
      ? {'code': _pixCode, 'reference': 'K7M2Q9XA4B', 'amount': total}
      : null,
  'successUrl': 'https://app.example.com/ok',
  'cancelUrl': 'https://app.example.com/back',
  'expiresAt': '2026-12-14T12:00:00Z',
};

Map<String, Object?> _answer(
  Map<String, Object?> view, {
  Map<String, Object?>? entry,
  String? action,
  List<String> messages = const [],
  List<String> errors = const [],
}) => {
  ...envelope({
    'checkout': view,
    'cardEntry': entry,
    'customerAction': action,
  }, errors: errors),
  'messages': messages,
};

/// `GET /api/checkouts/{id}`'s answer: the page alone.
Map<String, Object?> _shown(Map<String, Object?> view) =>
    envelope({'checkout': view});

Map<String, Object?> _entry({
  String company = 'stripe',
  String mode = 'PayAndSave',
}) => {
  'company': company,
  'clientKey': 'pk_test_1',
  'clientData': {'mode': 'payment', 'currency': 'brl', 'amount': '1000'},
  'mode': mode,
  'amount': mode == 'Save' ? 0 : 1000,
  'currency': 'BRL',
};

/// The company's card fields, typed into by the test: one per company, so a test can see which company's loaded.
class _FakeCardFields implements CardFields {
  _FakeCardFields(this.company);

  final String company;
  CardFieldsException? refusal;
  final actions = <String>[];
  var disposed = false;

  @override
  Widget view(CardEntry entry, String languageCode) =>
      Text('fields of ${entry.company}', key: Key('fields-${entry.company}'));

  @override
  Future<String> tokenize() async {
    if (refusal case final refused?) {
      throw refused;
    }
    return 'ctoken_$company';
  }

  @override
  Future<void> handleCustomerAction(String action) async => actions.add(action);

  @override
  void dispose() => disposed = true;
}

class _Harness {
  final api = FakeApi();
  final fields = <String, _FakeCardFields>{};
  final left = <Uri>[];
  final preferences = MemoryPreferences();

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en', 'US'),
  }) => pumpApp(
    tester,
    api,
    at: _page,
    locale: locale,
    preferences: preferences,
    overrides: [
      cardFieldsProvider.overrideWithValue(
        (company) => fields[company] = _FakeCardFields(company),
      ),
      leaveProvider.overrideWithValue((address) async => left.add(address)),
    ],
  );

  /// A checkout whose customer has given their details in Brazil.
  void detailsGiven({Map<String, Object?>? view}) => api.on(
    'GET $_api',
    FakeResponse(200, _shown(view ?? _view(currency: 'BRL'))),
  );

  List<FakeRequest> requests(String route) => [
    for (final request in api.requests)
      if ('${request.method} ${request.path}' == route) request,
  ];
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'given a checkout, when a Portuguese browser opens it, then the product, its prices and the form show in Portuguese',
    (tester) async {
      final harness = _Harness()
        ..api.on('GET $_api', FakeResponse(200, _shown(_view())));

      await harness.pump(tester, locale: const Locale('pt', 'BR'));

      expect(find.text('Pro'), findsOneWidget);
      expect(find.text('Vendido por Alpha'), findsOneWidget);
      expect(find.textContaining('por mês'), findsOneWidget);
      expect(find.textContaining('R\$'), findsOneWidget);
      expect(find.text('Seus dados'), findsOneWidget);
    },
  );

  testWidgets(
    'given the page in Portuguese, when the customer switches to English, then it shows in English and stays so',
    (tester) async {
      final harness = _Harness()
        ..api.on('GET $_api', FakeResponse(200, _shown(_view())));
      await harness.pump(tester, locale: const Locale('pt', 'BR'));

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Your details'), findsOneWidget);
      expect(harness.preferences.read(languageKey), 'en');
    },
  );

  testWidgets(
    'given no checkout at the address, when it is opened, then the page says so',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'GET $_api',
          FakeResponse(
            404,
            envelope(null, errors: [CheckoutMessages.notFound]),
          ),
        );

      await harness.pump(tester);

      expect(
        find.text(
          'This checkout does not exist. Check the link the app gave you.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a new checkout, when the customer gives their details and pays by card, then they return to the app',
    (tester) async {
      final harness = _Harness();
      harness.api
        ..on('GET $_api', FakeResponse(200, _shown(_view())))
        ..on(
          'PUT $_api/customer',
          FakeResponse(200, _answer(_view(currency: 'BRL'))),
        )
        ..on(
          'POST $_api/card-entry',
          FakeResponse(200, _answer(_view(currency: 'BRL'), entry: _entry())),
        )
        ..on(
          'POST $_api/payments',
          FakeResponse(200, _answer(_view(state: 'Paid', currency: 'BRL'))),
        );
      await harness.pump(tester);

      await tester.enterText(
        find.byKey(const Key('checkout-email')),
        'ada@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('checkout-name')),
        'Ada Lovelace',
      );
      await tester.tap(find.byKey(const Key('checkout-country')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Brazil').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('checkout-tax-number')),
        '529.982.247-25',
      );
      await _tap(tester, const Key('checkout-continue'));
      await _tap(tester, const Key('checkout-pay-by-card'));
      final loaded = find
          .byKey(const Key('fields-stripe'))
          .evaluate()
          .isNotEmpty;
      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('checkout-pay')),
          matching: find.byType(Text),
        ),
      );
      await _tap(tester, const Key('checkout-pay'));

      expect(harness.requests('PUT $_api/customer').single.body, {
        'email': 'ada@example.com',
        'name': 'Ada Lovelace',
        'billingCountry': 'BR',
        'taxNumber': '529.982.247-25',
      });
      expect(loaded, isTrue);
      expect(label.data, contains('Pay R\$'));
      expect(harness.requests('POST $_api/payments').single.body, {
        'entryToken': 'ctoken_stripe',
      });
      expect(find.byKey(const Key('checkout-paid')), findsOneWidget);
      expect(harness.left, [Uri.parse('https://app.example.com/ok')]);
    },
  );

  testWidgets(
    'given details the API refuses, when the customer continues, then the field says why',
    (tester) async {
      final harness = _Harness();
      harness.api
        ..on('GET $_api', FakeResponse(200, _shown(_view())))
        ..on(
          'PUT $_api/customer',
          FakeResponse(
            400,
            _answer(
              _view(),
              errors: [
                CheckoutMessages.emailInvalid,
                CheckoutMessages.nameInvalid,
              ],
            ),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-continue'));

      expect(find.text('Type a valid email.'), findsOneWidget);
      expect(
        find.text('Type your name, up to 200 characters.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the card is declined, when the customer pays, then they are told and new card fields load',
    (tester) async {
      final harness = _Harness()..detailsGiven();
      harness.api
        ..on(
          'POST $_api/card-entry',
          FakeResponse(200, _answer(_view(currency: 'BRL'), entry: _entry())),
        )
        ..on(
          'POST $_api/payments',
          FakeResponse(
            402,
            _answer(
              _view(state: 'Failed', currency: 'BRL'),
              errors: [CheckoutMessages.declined],
            ),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));
      await _tap(tester, const Key('checkout-pay'));

      expect(
        find.text('Your card was declined. Try another card.'),
        findsOneWidget,
      );
      expect(harness.requests('POST $_api/card-entry'), hasLength(2));
      expect(find.byKey(const Key('checkout-pay')), findsOneWidget);
      expect(harness.left, isEmpty);
    },
  );

  testWidgets(
    'given the payment company fails, when the customer pays, then the next company\'s fields load to enter the card again',
    (tester) async {
      final harness = _Harness()..detailsGiven();
      var entries = 0;
      harness.api
        ..route(
          'POST $_api/card-entry',
          (_) => FakeResponse(
            200,
            _answer(
              _view(currency: 'BRL'),
              entry: _entry(company: entries++ == 0 ? 'stripe' : 'other'),
            ),
          ),
        )
        ..on(
          'POST $_api/payments',
          FakeResponse(
            503,
            _answer(
              _view(currency: 'BRL'),
              errors: [CheckoutMessages.cardAccountFailed],
            ),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));
      await _tap(tester, const Key('checkout-pay'));

      expect(
        find.text(
          'The payment company could not take your card. Enter it again.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('fields-other')), findsOneWidget);
      expect(harness.fields['stripe']!.disposed, isTrue);
    },
  );

  testWidgets(
    'given every card account failed, when the customer asks for the card fields, then card payment is unavailable',
    (tester) async {
      final harness = _Harness()..detailsGiven();
      harness.api.on(
        'POST $_api/card-entry',
        FakeResponse(
          503,
          _answer(
            _view(currency: 'BRL'),
            errors: [CheckoutMessages.cardUnavailable],
          ),
        ),
      );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));

      expect(
        find.text('Card payment is unavailable right now. Try again later.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-pay-by-card')), findsNothing);
    },
  );

  testWidgets(
    'given a Brazilian card on a USD checkout, when the customer pays, then they are asked to choose Brazil',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(view: _view(currency: 'USD', total: 300));
      harness.api
        ..on(
          'POST $_api/card-entry',
          FakeResponse(
            200,
            _answer(_view(currency: 'USD', total: 300), entry: _entry()),
          ),
        )
        ..on(
          'POST $_api/payments',
          FakeResponse(
            402,
            _answer(
              _view(state: 'Failed', currency: 'USD', total: 300),
              errors: [CheckoutMessages.cardCurrencyMismatch],
            ),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));
      await _tap(tester, const Key('checkout-pay'));

      expect(
        find.text(
          'A card issued in Brazil pays in reais only: choose Brazil as your billing country.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-country')), findsOneWidget);
      expect(find.byKey(const Key('checkout-pay')), findsNothing);
    },
  );

  testWidgets(
    'given the bank asks the customer to confirm, when they pay, then the company\'s step runs and the payment is read back',
    (tester) async {
      final harness = _Harness()..detailsGiven();
      harness.api
        ..on(
          'POST $_api/card-entry',
          FakeResponse(200, _answer(_view(currency: 'BRL'), entry: _entry())),
        )
        ..on(
          'POST $_api/payments',
          FakeResponse(
            202,
            _answer(
              _view(state: 'Processing', currency: 'BRL'),
              action: 'pi_secret',
            ),
          ),
        )
        ..on(
          'POST $_api/refresh',
          FakeResponse(200, _answer(_view(state: 'Paid', currency: 'BRL'))),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));
      await _tap(tester, const Key('checkout-pay'));

      expect(harness.fields['stripe']!.actions, ['pi_secret']);
      expect(harness.requests('POST $_api/refresh'), hasLength(1));
      expect(harness.left, [Uri.parse('https://app.example.com/ok')]);
    },
  );

  testWidgets(
    'given a payment being confirmed, when the page asks again, then it returns to the app once paid',
    (tester) async {
      final harness = _Harness()..detailsGiven();
      var refreshes = 0;
      harness.api
        ..on(
          'POST $_api/card-entry',
          FakeResponse(200, _answer(_view(currency: 'BRL'), entry: _entry())),
        )
        ..on(
          'POST $_api/payments',
          FakeResponse(
            202,
            _answer(
              _view(state: 'Processing', currency: 'BRL'),
              messages: [CheckoutMessages.processing],
            ),
          ),
        )
        ..route(
          'POST $_api/refresh',
          (_) => FakeResponse(
            200,
            _answer(
              _view(
                state: refreshes++ == 0 ? 'Processing' : 'Paid',
                currency: 'BRL',
              ),
            ),
          ),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));
      // The spinner never settles: pump by hand until the page asks again.
      await tester.ensureVisible(find.byKey(const Key('checkout-pay')));
      await tester.tap(find.byKey(const Key('checkout-pay')));
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final waiting = find.text('Confirming your payment…').evaluate().length;
      final asked = refreshes;
      await tester.pump(checkoutPollInterval);
      await tester.pump();
      final stillWaiting = find
          .text('Confirming your payment…')
          .evaluate()
          .length;
      await tester.pump(checkoutPollInterval);
      await tester.pumpAndSettle();

      expect((waiting, asked, stillWaiting), (1, 0, 1));
      expect(refreshes, 2);
      expect(find.byKey(const Key('checkout-paid')), findsOneWidget);
      expect(harness.left, [Uri.parse('https://app.example.com/ok')]);
    },
  );

  testWidgets(
    'given the card fields cannot load, when the customer pays, then they are told and nothing is sent',
    (tester) async {
      final harness = _Harness()..detailsGiven();
      harness.api.on(
        'POST $_api/card-entry',
        FakeResponse(200, _answer(_view(currency: 'BRL'), entry: _entry())),
      );
      await harness.pump(tester);
      await _tap(tester, const Key('checkout-pay-by-card'));
      harness.fields['stripe']!.refusal = const CardFieldsException(
        'blocked',
        true,
      );

      await _tap(tester, const Key('checkout-pay'));

      expect(
        find.textContaining('The card fields could not load.'),
        findsOneWidget,
      );
      expect(harness.requests('POST $_api/payments'), isEmpty);
    },
  );

  testWidgets(
    'given a seller that takes coupon codes, when the customer applies one and it is refused, then they are told',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(view: _view(currency: 'BRL', couponCodesAllowed: true));
      var applied = 0;
      harness.api.route(
        'PUT $_api/coupon',
        (_) => applied++ == 0
            ? FakeResponse(
                400,
                _answer(
                  _view(currency: 'BRL', couponCodesAllowed: true),
                  errors: ['This coupon code does not exist.'],
                ),
              )
            : FakeResponse(
                200,
                _answer(
                  _view(
                    currency: 'BRL',
                    couponCodesAllowed: true,
                    coupon: 'WELCOME',
                    total: 900,
                    discount: 100,
                  ),
                ),
              ),
      );
      await harness.pump(tester);

      await tester.enterText(find.byKey(const Key('checkout-coupon')), 'NOPE');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      final refused = find
          .text('This coupon can\'t be used here.')
          .evaluate()
          .length;
      await tester.enterText(
        find.byKey(const Key('checkout-coupon')),
        'WELCOME',
      );
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(refused, 1);
      expect(harness.requests('PUT $_api/coupon').last.body, {
        'code': 'WELCOME',
      });
      expect(find.text('Remove coupon WELCOME'), findsOneWidget);
      expect(find.textContaining('9.00'), findsOneWidget);
    },
  );

  testWidgets(
    'given a trial, when the card fields load, then the card is saved to start it',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(view: _view(currency: 'BRL', trialDays: 14));
      harness.api.on(
        'POST $_api/card-entry',
        FakeResponse(
          200,
          _answer(
            _view(currency: 'BRL', trialDays: 14),
            entry: _entry(mode: 'Save'),
          ),
        ),
      );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-card'));

      expect(find.text('14-day free trial'), findsOneWidget);
      expect(find.text('Save card and start the trial'), findsOneWidget);
    },
  );

  testWidgets(
    'given a checkout, when the customer leaves, then they return to the app\'s cancellation address',
    (tester) async {
      final harness = _Harness()
        ..api.on('GET $_api', FakeResponse(200, _shown(_view())));
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-leave'));

      expect(harness.left, [Uri.parse('https://app.example.com/back')]);
    },
  );

  for (final (state, suspended, message) in [
    (
      'Expired',
      false,
      'This checkout has expired. Go back to the app to start again.',
    ),
    ('Canceled', false, 'This checkout was canceled.'),
    ('Open', true, 'This seller cannot take payments now.'),
  ]) {
    testWidgets(
      'given a checkout $state${suspended ? ' of a suspended seller' : ''}, when it is opened, then no payment is offered',
      (tester) async {
        final harness = _Harness()
          ..api.on(
            'GET $_api',
            FakeResponse(
              200,
              _shown(_view(state: state, suspended: suspended)),
            ),
          );

        await harness.pump(tester);

        expect(find.text(message), findsOneWidget);
        expect(find.byKey(const Key('checkout-continue')), findsNothing);
      },
    );
  }

  testWidgets(
    'given a paid checkout, when it is opened, then it says so and leads back to the app',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'GET $_api',
          FakeResponse(200, _shown(_view(state: 'Paid', currency: 'BRL'))),
        );
      await harness.pump(tester);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('checkout-paid')), findsOneWidget);
      expect(harness.left, [Uri.parse('https://app.example.com/ok')]);
    },
  );

  // FR-CK-36 to FR-CK-38, AF-17 and AF-18.

  testWidgets(
    'given an email the app gave, when the page opens, then it is shown and cannot be changed',
    (tester) async {
      final harness = _Harness()
        ..api.on(
          'GET $_api',
          FakeResponse(
            200,
            _shown(_view(email: 'ada@example.com', emailFixed: true)),
          ),
        );

      await harness.pump(tester);

      final field = tester.widget<TextField>(
        find.byKey(const Key('checkout-email')),
      );
      expect(field.readOnly, isTrue);
      expect(field.controller!.text, 'ada@example.com');
      expect(
        find.text("Given by the app you came from; it can't be changed here."),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    "given a customer's email typed, when the code sent to it is confirmed, then the customer may pay by card",
    (tester) async {
      final waiting = _view(
        currency: 'BRL',
        emailCodeSent: true,
        emailCodeTriesLeft: 5,
      );
      final harness = _Harness();
      harness.api
        ..on('GET $_api', FakeResponse(200, _shown(_view())))
        ..on(
          'PUT $_api/customer',
          FakeResponse(
            200,
            _answer(
              waiting,
              messages: ['We sent a code to this email: type it to go on.'],
            ),
          ),
        )
        ..on(
          'POST $_api/email-code',
          FakeResponse(
            200,
            _answer(_view(currency: 'BRL'), messages: ['Email confirmed.']),
          ),
        );
      await harness.pump(tester);
      await tester.enterText(
        find.byKey(const Key('checkout-email')),
        'ada@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('checkout-name')),
        'Ada Lovelace',
      );
      await tester.tap(find.byKey(const Key('checkout-country')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Brazil').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('checkout-tax-number')),
        '529.982.247-25',
      );
      await _tap(tester, const Key('checkout-continue'));

      expect(find.byKey(const Key('checkout-pay-by-card')), findsNothing);
      expect(
        find.textContaining('We sent a 6-digit code to ada@example.com'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('checkout-email-code')),
        '123456',
      );
      await _tap(tester, const Key('checkout-confirm-code'));

      expect(harness.requests('POST $_api/email-code').single.body, {
        'code': '123456',
      });
      expect(find.byKey(const Key('checkout-pay-by-card')), findsOneWidget);
      expect(find.byKey(const Key('checkout-email-code')), findsNothing);
    },
  );

  testWidgets(
    'given a code waiting, when a wrong code is typed, then the page says how many tries are left',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(
          view: _view(
            currency: 'BRL',
            emailCodeSent: true,
            emailCodeTriesLeft: 5,
          ),
        );
      harness.api.on(
        'POST $_api/email-code',
        FakeResponse(
          400,
          _answer(
            _view(currency: 'BRL', emailCodeSent: true, emailCodeTriesLeft: 4),
            errors: [CheckoutMessages.emailCodeWrong],
          ),
        ),
      );
      await harness.pump(tester);

      await tester.enterText(
        find.byKey(const Key('checkout-email-code')),
        '000000',
      );
      await _tap(tester, const Key('checkout-confirm-code'));

      expect(
        find.text('This code is not right. 4 tries left.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-pay-by-card')), findsNothing);
    },
  );
  // UC-24: manual Pix.

  testWidgets(
    'given Pix offered beside the card, when the customer pays with Pix, then the QR code and the code to copy show and the page waits for the seller',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(view: _view(currency: 'BRL', pixOffered: true));
      harness.api
        ..on(
          'POST $_api/payments',
          FakeResponse(
            202,
            _answer(
              _view(state: 'Processing', currency: 'BRL', pix: true),
              messages: [
                "Pay with Pix from your bank's app; the seller confirms the payment.",
              ],
            ),
          ),
        )
        ..on(
          'POST $_api/refresh',
          FakeResponse(
            200,
            _answer(_view(state: 'Processing', currency: 'BRL', pix: true)),
          ),
        );
      await harness.pump(tester);
      final offered = (
        find.byKey(const Key('checkout-pay-by-card')).evaluate().length,
        find.byKey(const Key('checkout-pay-by-pix')).evaluate().length,
      );

      await _tap(tester, const Key('checkout-pay-by-pix'));

      expect(offered, (1, 1));
      expect(harness.requests('POST $_api/payments').single.body, {
        'method': 'ManualPix',
      });
      expect(find.byKey(const Key('checkout-pix-qr')), findsOneWidget);
      expect(
        tester.widget<QrImageView>(find.byType(QrImageView)).semanticsLabel,
        'QR code of the Pix payment',
      );
      expect(find.text(_pixCode), findsOneWidget);
      expect(find.textContaining('with Pix'), findsOneWidget);
      expect(
        find.textContaining('Alpha confirms the payment by hand'),
        findsOneWidget,
      );
      expect(find.text('Confirming your payment…'), findsNothing);
      expect(find.byKey(const Key('checkout-pay-by-pix')), findsNothing);

      // Asked again more slowly than a card's confirmation: the seller answers by hand.
      await tester.pump(checkoutPollInterval);
      final early = harness.requests('POST $_api/refresh').length;
      await tester.pump(manualPixPollInterval);
      await tester.pump();

      expect(early, 0);
      expect(harness.requests('POST $_api/refresh').length, 1);
      expect(find.byKey(const Key('checkout-pix-qr')), findsOneWidget);
    },
  );

  testWidgets(
    'given the Pix code, when the customer copies it, then it is on the clipboard and they are told',
    (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final harness = _Harness()
        ..detailsGiven(
          view: _view(state: 'Processing', currency: 'BRL', pix: true),
        );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pix-copy'));

      expect(copied, [_pixCode]);
      expect(find.text('Code copied.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a checkout waiting for a Pix payment, when the seller confirms it, then the page returns to the app',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(
          view: _view(state: 'Processing', currency: 'BRL', pix: true),
        );
      var refreshes = 0;
      harness.api.route('POST $_api/refresh', (_) {
        refreshes++;
        return switch (refreshes) {
          // A lost answer does not stop the page from asking again.
          1 => const FakeResponse(500),
          2 => FakeResponse(
            200,
            _answer(_view(state: 'Processing', currency: 'BRL', pix: true)),
          ),
          _ => FakeResponse(
            200,
            _answer(_view(state: 'Paid', currency: 'BRL')),
          ),
        };
      });
      await harness.pump(tester);
      final waiting = find
          .byKey(const Key('checkout-pix-qr'))
          .evaluate()
          .length;

      await tester.pump(manualPixPollInterval);
      await tester.pump();
      final afterLost = find
          .byKey(const Key('checkout-pix-qr'))
          .evaluate()
          .length;
      await tester.pump(manualPixPollInterval);
      await tester.pump();
      await tester.pump(manualPixPollInterval);
      await tester.pumpAndSettle();

      expect((waiting, afterLost), (1, 1));
      expect(refreshes, 3);
      expect(find.byKey(const Key('checkout-paid')), findsOneWidget);
      expect(harness.left, [Uri.parse('https://app.example.com/ok')]);
    },
  );

  testWidgets(
    'given a Pix payment the seller rejected, when the page shows it, then it says so and the customer may pay again',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(
          view: _view(
            state: 'Failed',
            currency: 'BRL',
            pixOffered: true,
            failureCode: 'manual_pix_rejected',
          ),
        );

      await harness.pump(tester);

      expect(
        find.textContaining('Alpha did not find your Pix payment'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-pay-by-pix')), findsOneWidget);
      expect(find.byKey(const Key('checkout-pay-by-card')), findsOneWidget);
    },
  );

  testWidgets(
    'given a checkout waiting for a Pix payment, when the seller rejects it, then the page says so and offers to pay again',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(
          view: _view(state: 'Processing', currency: 'BRL', pix: true),
        );
      harness.api.on(
        'POST $_api/refresh',
        FakeResponse(
          200,
          _answer(
            _view(
              state: 'Failed',
              currency: 'BRL',
              pixOffered: true,
              failureCode: 'manual_pix_rejected',
            ),
          ),
        ),
      );
      await harness.pump(tester);

      await tester.pump(manualPixPollInterval);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('checkout-pix-qr')), findsNothing);
      expect(
        find.textContaining('Alpha did not find your Pix payment'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-pay-by-pix')), findsOneWidget);
    },
  );

  testWidgets(
    'given Pix offered and no card account, when the page shows, then Pix is the way to pay',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(
          view: _view(currency: 'BRL', card: false, pixOffered: true),
        );

      await harness.pump(tester);

      expect(find.byKey(const Key('checkout-pay-by-pix')), findsOneWidget);
      expect(find.byKey(const Key('checkout-pay-by-card')), findsNothing);
      expect(
        find.text('Card payment is not available in this currency.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given Pix not offered, when the page shows, then only the card is',
    (tester) async {
      final harness = _Harness()..detailsGiven();

      await harness.pump(tester);

      expect(find.byKey(const Key('checkout-pay-by-card')), findsOneWidget);
      expect(find.byKey(const Key('checkout-pay-by-pix')), findsNothing);
    },
  );

  testWidgets(
    'given Pix turned off meanwhile, when the customer pays with Pix, then they are told and Pix is no longer offered',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(view: _view(currency: 'BRL', pixOffered: true));
      harness.api.on(
        'POST $_api/payments',
        FakeResponse(
          409,
          _answer(
            _view(currency: 'BRL'),
            errors: [CheckoutMessages.manualPixNotOffered],
          ),
        ),
      );
      await harness.pump(tester);

      await _tap(tester, const Key('checkout-pay-by-pix'));

      expect(
        find.text('Pix is no longer offered for this checkout.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-pay-by-pix')), findsNothing);
      expect(find.byKey(const Key('checkout-pay-by-card')), findsOneWidget);
    },
  );

  testWidgets(
    'given a checkout waiting for a Pix payment, when a Portuguese browser opens it, then it reads in Portuguese',
    (tester) async {
      final harness = _Harness()
        ..detailsGiven(
          view: _view(state: 'Processing', currency: 'BRL', pix: true),
        );

      await harness.pump(tester, locale: const Locale('pt', 'BR'));

      expect(find.textContaining('com Pix'), findsOneWidget);
      expect(find.text('Copiar código'), findsOneWidget);
      expect(
        find.textContaining('Alpha confirma o pagamento manualmente'),
        findsOneWidget,
      );
    },
  );
}
