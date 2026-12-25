import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/l10n/app_localizations.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/features/checkout/presentation/checkout_screen.dart';
import 'package:moneta_ui/shared/leave.dart';

import '../../support/fake_api.dart';
import '../../support/fake_stripe.dart';
import '../../support/pump_app.dart';
import '../../support/real_metrics.dart';

const _id = 'c0ffee00-0000-4000-8000-000000000001';
const _api = '/api/checkouts/$_id';
const _summary = Key('checkout-summary');

Map<String, Object?> _view({
  String state = 'Open',
  String? currency,
  int? trialDays,
  bool couponCodesAllowed = true,
}) => {
  'id': _id,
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
  'couponCodesAllowed': couponCodesAllowed,
  'methods': currency == null ? <String>[] : ['Card'],
  'failureCode': null,
  'successUrl': 'https://app.example.com/ok',
  'cancelUrl': 'https://app.example.com/back',
  'expiresAt': '2026-12-14T12:00:00Z',
};

Map<String, Object?> _answer(Map<String, Object?> view, {bool entry = false}) =>
    envelope({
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
    });

/// Stands in for Stripe's frame at the height the real fields are given.
class _CardFields implements CardFields {
  @override
  Widget view(CardEntry entry, String languageCode) =>
      const SizedBox(key: Key('fields'), height: 320);

  @override
  Future<String> tokenize() async => 'ctoken';

  @override
  Future<void> handleCustomerAction(String action) async {}

  @override
  void dispose() {}
}

Future<FakeApi> _pump(
  WidgetTester tester,
  Map<String, Object?> view, {
  required Size size,
  Locale locale = const Locale('en', 'US'),
  CardFields Function()? fields,
}) async {
  final api = FakeApi()
    ..on('GET $_api', FakeResponse(200, envelope({'checkout': view})))
    ..on('POST $_api/card-entry', FakeResponse(200, _answer(view, entry: true)))
    ..on(
      'POST $_api/payments',
      FakeResponse(200, _answer(_view(state: 'Paid', currency: 'BRL'))),
    );
  await pumpApp(
    tester,
    api,
    at: '/checkout/$_id',
    locale: locale,
    size: size,
    overrides: [
      cardFieldsProvider.overrideWithValue(
        (company) => fields?.call() ?? _CardFields(),
      ),
      leaveProvider.overrideWithValue((address) async {}),
    ],
  );
  return api;
}

/// Runs [body] and returns what it reported to [FlutterError.onError], such as a `RenderFlex` overflow.
Future<List<FlutterErrorDetails>> _errorsDuring(
  Future<void> Function() body,
) async {
  final errors = <FlutterErrorDetails>[];
  final reportError = FlutterError.onError;
  FlutterError.onError = errors.add;
  try {
    await body();
  } finally {
    FlutterError.onError = reportError;
  }
  return errors;
}

/// Resizes the window, as zooming the browser, turning a tablet or snapping a window does.
Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadRealMetrics);

  for (final width in const [360.0, 1440.0]) {
    testWidgets(
      'given the details summed up at $width, when the checkout shows, then the way to change them ends on the column\'s edge, on the heading\'s line',
      (tester) async {
        await _pump(tester, _view(currency: 'BRL'), size: Size(width, 1200));

        final button = find.widgetWithText(TextButton, 'Change details');
        // The coupon's row runs across the column, its button to the column's end.
        final edge = tester
            .getRect(find.widgetWithText(OutlinedButton, 'Apply'))
            .right;
        // The button's own edge, highlight and all, on the column's edge: nothing hangs past it.
        expect(tester.getTopRight(button).dx, edge);
        expect(
          tester.getCenter(button).dy,
          closeTo(tester.getCenter(find.text('Your details')).dy, 1),
        );
        expect(
          tester.getTopLeft(find.text('Your details')).dx,
          tester.getTopLeft(find.byKey(const Key('checkout-coupon'))).dx,
        );
      },
    );
  }

  for (final locale in const [Locale('pt', 'BR'), Locale('en', 'US')]) {
    testWidgets(
      'given a phone in ${locale.languageCode}, when the details form shows, then the country\'s hint is whole, in the app\'s typeface',
      (tester) async {
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final theme = MonetaTheme.light();
        final api = FakeApi()
          ..on('GET $_api', FakeResponse(200, envelope({'checkout': _view()})));
        await tester.pumpWidget(
          ProviderScope(
            overrides: fakeApiOverrides(api),
            child: MaterialApp(
              theme: theme.copyWith(
                textTheme: theme.textTheme.apply(fontFamily: realMetricsFamily),
                inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                  helperStyle: withRealMetrics(
                    theme.inputDecorationTheme.helperStyle!,
                  ),
                ),
              ),
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CheckoutScreen(checkoutId: _id),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final hint = lookupAppLocalizations(locale).checkoutCountryHint;

        final paragraph = tester.renderObject<RenderParagraph>(find.text(hint));
        expect(paragraph.text.style?.fontFamily, contains(realMetricsFamily));
        expect(paragraph.didExceedMaxLines, isFalse);
      },
    );
  }

  testWidgets(
    "given Stripe's fields shown in a desktop window, when the window narrows to a tablet's and widens again, then the page element holding Stripe's frame is the one first created, and what the customer typed stays",
    (tester) async {
      final stripe = FakeStripe();
      addTearDown(stripe.dispose);
      await _pump(
        tester,
        _view(currency: 'BRL'),
        size: const Size(1440, 900),
        fields: stripe.fields,
      );
      await tester.ensureVisible(find.byKey(const Key('checkout-pay-by-card')));
      await tester.tap(find.byKey(const Key('checkout-pay-by-card')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('checkout-coupon')),
        'WELCOME',
      );
      final coupon = tester.state(find.byKey(const Key('checkout-coupon')));

      await _resize(tester, const Size(768, 1024));
      final hostsWhenNarrow = stripe.hosts;
      await _resize(tester, const Size(1440, 900));

      expect(hostsWhenNarrow, 1);
      expect(stripe.hosts, 1);
      expect(stripe.mounts, hasLength(1));
      expect(stripe.destroyed, 0);
      expect(
        tester.state(find.byKey(const Key('checkout-coupon'))),
        same(coupon),
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('checkout-coupon')))
            .controller!
            .text,
        'WELCOME',
      );
    },
  );

  testWidgets(
    "given Stripe's fields shown on a phone, when the phone turns to landscape and back, then the page element holding Stripe's frame is the one first created, and what the customer typed stays",
    (tester) async {
      final stripe = FakeStripe();
      addTearDown(stripe.dispose);
      await _pump(
        tester,
        _view(currency: 'BRL'),
        size: const Size(360, 760),
        fields: stripe.fields,
      );
      await tester.ensureVisible(find.byKey(const Key('checkout-pay-by-card')));
      await tester.tap(find.byKey(const Key('checkout-pay-by-card')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('checkout-coupon')));
      await tester.enterText(
        find.byKey(const Key('checkout-coupon')),
        'WELCOME',
      );
      final coupon = tester.state(find.byKey(const Key('checkout-coupon')));

      for (final size in const [Size(760, 360), Size(360, 760)]) {
        await _resize(tester, size);

        expect(stripe.hosts, 1, reason: '$size');
        expect(stripe.mounts, hasLength(1), reason: '$size');
        expect(stripe.destroyed, 0, reason: '$size');
        expect(
          tester.state(find.byKey(const Key('checkout-coupon'))),
          same(coupon),
          reason: '$size',
        );
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('checkout-coupon')))
              .controller!
              .text,
          'WELCOME',
          reason: '$size',
        );
      }
    },
  );

  testWidgets(
    'given details typed in a desktop window, when the window narrows to a tablet\'s and widens again, then the fields keep what was typed',
    (tester) async {
      await _pump(tester, _view(), size: const Size(1440, 1600));
      await tester.enterText(
        find.byKey(const Key('checkout-email')),
        'ada@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('checkout-name')),
        'Ada Lovelace',
      );
      // A window tall enough for the menu to build Brazil's row.
      await tester.tap(find.byKey(const Key('checkout-country')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Brazil').last);
      await tester.pumpAndSettle();
      final states = [
        for (final key in [
          'checkout-email',
          'checkout-name',
          'checkout-country',
        ])
          tester.state(find.byKey(Key(key))),
      ];

      await _resize(tester, const Size(768, 1600));
      await _resize(tester, const Size(1440, 1600));

      expect(
        [
          for (final key in [
            'checkout-email',
            'checkout-name',
            'checkout-country',
          ])
            tester.state(find.byKey(Key(key))),
        ],
        [for (final state in states) same(state)],
      );
      String typed(String key) =>
          tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
      expect(typed('checkout-email'), 'ada@example.com');
      expect(typed('checkout-name'), 'Ada Lovelace');
      expect(
        find.descendant(
          of: find.byKey(const Key('checkout-country')),
          matching: find.text('Brazil'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout-tax-number')), findsOneWidget);
    },
  );

  for (final (width, beside) in const [(1032.0, true), (1031.0, false)]) {
    testWidgets(
      'given a window ${width.round()} wide, when the customer gives their details, then the summary is ${beside ? 'beside the form, which is a form wide' : 'above the form'}',
      (tester) async {
        await _pump(tester, _view(), size: Size(width, 900));

        final summary = tester.getRect(find.byKey(_summary));
        final email = tester.getRect(find.byKey(const Key('checkout-email')));
        if (beside) {
          expect(summary.left, greaterThan(email.right));
          expect(email.width, BifrostSizes.formMax);
        } else {
          expect(summary.bottom, lessThan(email.top));
          expect(summary.width, email.width);
        }
      },
    );
  }

  testWidgets(
    'given a phone in Portuguese with the card fields shown, when the customer pays, then nothing overflows and the pay button scrolls into view and takes the tap',
    (tester) async {
      late FakeApi api;
      final errors = await _errorsDuring(() async {
        api = await _pump(
          tester,
          _view(currency: 'BRL', trialDays: 14),
          size: const Size(360, 760),
          locale: const Locale('pt', 'BR'),
        );
        await tester.ensureVisible(
          find.byKey(const Key('checkout-pay-by-card')),
        );
        await tester.tap(find.byKey(const Key('checkout-pay-by-card')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('checkout-pay')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('checkout-pay')));
        await tester.pumpAndSettle();
      });

      expect(errors, isEmpty);
      expect(
        api.requests.where((request) => request.path == '$_api/payments'),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'given a desktop window, when the customer gives their details, then the summary is beside the form, on its right, top-aligned with the title',
    (tester) async {
      await _pump(tester, _view(), size: const Size(1440, 900));

      final summary = tester.getRect(find.byKey(_summary));
      final email = tester.getRect(find.byKey(const Key('checkout-email')));
      final title = tester.getRect(find.text('Checkout'));
      expect(summary.left, greaterThan(email.right));
      expect(summary.top, title.top);
      expect(email.width, BifrostSizes.formMax);
    },
  );

  testWidgets(
    'given a tablet window, when the customer gives their details, then the summary is above the form',
    (tester) async {
      await _pump(tester, _view(), size: const Size(768, 1024));

      final summary = tester.getRect(find.byKey(_summary));
      final email = tester.getRect(find.byKey(const Key('checkout-email')));
      expect(summary.bottom, lessThan(email.top));
      expect(summary.width, email.width);
    },
  );

  testWidgets(
    'given a paid checkout in a desktop window, when opened, then its message stays in a column a form wide',
    (tester) async {
      await _pump(
        tester,
        _view(state: 'Paid', currency: 'BRL'),
        size: const Size(1440, 900),
      );

      expect(
        tester.getSize(find.byType(BifrostPanel)).width,
        BifrostSizes.formMax,
      );
      expect(find.byKey(const Key('checkout-paid')), findsOneWidget);
    },
  );

  testWidgets(
    'given a trial, when the summary shows, then the trial is a pill, its text shown once',
    (tester) async {
      await _pump(
        tester,
        _view(currency: 'BRL', trialDays: 14),
        size: const Size(1440, 900),
      );

      expect(find.text('14-day free trial'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('14-day free trial'),
          matching: find.byType(BifrostStatusPill),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given the details step, when drawn, then its primary button spans its column and leaving is a text button under it',
    (tester) async {
      await _pump(tester, _view(), size: const Size(1440, 900));

      final email = tester.getRect(find.byKey(const Key('checkout-email')));
      final next = tester.getRect(find.byKey(const Key('checkout-continue')));
      final leave = find.byKey(const Key('checkout-leave'));
      expect(next.left, email.left);
      expect(next.width, email.width);
      expect(tester.widget(leave), isA<TextButton>());
      expect(tester.getRect(leave).top, greaterThan(next.bottom));
    },
  );
}
