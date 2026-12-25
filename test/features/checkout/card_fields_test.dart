import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/features/checkout/data/script_loader.dart';
import 'package:moneta_ui/features/checkout/data/stripe_bridge.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/features/checkout/presentation/stripe_appearance.dart';
import 'package:moneta_ui/shared/theme_mode.dart';

import '../../support/fake_api.dart';
import '../../support/fake_stripe.dart';
import '../../support/pump_app.dart';

const _id = 'c0ffee00-0000-4000-8000-000000000001';
const _api = '/api/checkouts/$_id';

const _entry = CardEntry(
  company: 'stripe',
  clientKey: 'pk_test_1',
  clientData: {'mode': 'payment', 'currency': 'brl', 'amount': '1000'},
  mode: 'PayAndSave',
  amount: 1000,
  currency: 'BRL',
);

FakeStripe _stripe() {
  final stripe = FakeStripe();
  addTearDown(stripe.dispose);
  return stripe;
}

/// The fields alone, in a theme the test switches.
Future<ValueNotifier<ThemeMode>> _pumpFields(
  WidgetTester tester,
  StripeCardFields fields,
) async {
  final mode = ValueNotifier(ThemeMode.light);
  addTearDown(mode.dispose);
  await tester.pumpWidget(
    ValueListenableBuilder<ThemeMode>(
      valueListenable: mode,
      builder: (context, value, _) => MaterialApp(
        theme: MonetaTheme.light(),
        darkTheme: MonetaTheme.dark(),
        themeMode: value,
        home: Scaffold(body: fields.view(_entry, 'en')),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return mode;
}

Map<String, Object?> _checkout() => {
  'id': _id,
  'state': 'Open',
  'sellerName': 'Alpha',
  'sellerSuspended': false,
  'productName': 'Pro',
  'productDescription': null,
  'productKind': 'Plan',
  'interval': 'Monthly',
  'trialDays': null,
  'perSeat': false,
  'quantity': 1,
  'amounts': [
    {'currency': 'BRL', 'amount': 1000},
  ],
  'couponCode': null,
  'currency': 'BRL',
  'subtotal': 1000,
  'discount': 0,
  'total': 1000,
  'email': 'ada@example.com',
  'emailFixed': false,
  'emailCodeSent': false,
  'emailCodeTriesLeft': null,
  'customerName': 'Ada Lovelace',
  'billingCountry': 'BR',
  'taxNumberRequired': false,
  'couponCodesAllowed': false,
  'methods': ['Card'],
  'failureCode': null,
  'successUrl': 'https://app.example.com/ok',
  'cancelUrl': 'https://app.example.com/back',
  'expiresAt': '2026-12-14T12:00:00Z',
};

void main() {
  final lightAppearance = stripeAppearance(MonetaTheme.light());
  final darkAppearance = stripeAppearance(MonetaTheme.dark());

  testWidgets(
    "given Stripe's fields in the checkout, when the person switches the theme, then Stripe is given the new theme's appearance once and the fields are not mounted again",
    (tester) async {
      final stripe = _stripe();
      final api = FakeApi()
        ..on(
          'GET $_api',
          FakeResponse(200, envelope({'checkout': _checkout()})),
        )
        ..on(
          'POST $_api/card-entry',
          FakeResponse(
            200,
            envelope({
              'checkout': _checkout(),
              'cardEntry': {
                'company': 'stripe',
                'clientKey': 'pk_test_1',
                'clientData': {
                  'mode': 'payment',
                  'currency': 'brl',
                  'amount': '1000',
                },
                'mode': 'PayAndSave',
                'amount': 1000,
                'currency': 'BRL',
              },
              'customerAction': null,
            }),
          ),
        );
      final container = await pumpApp(
        tester,
        api,
        at: '/checkout/$_id',
        overrides: [
          cardFieldsProvider.overrideWithValue((company) => stripe.fields()),
        ],
      );
      await tester.ensureVisible(find.byKey(const Key('checkout-pay-by-card')));
      await tester.tap(find.byKey(const Key('checkout-pay-by-card')));
      await tester.pumpAndSettle();
      final mountedWith = [...stripe.mounts];

      await container.read(themeModeProvider.notifier).choose(ThemeMode.dark);
      await tester.pumpAndSettle();

      expect(mountedWith, [lightAppearance]);
      expect(stripe.updates, [darkAppearance]);
      // The page element holding Stripe's frame is the one first created: the frame was not lost.
      expect(stripe.hosts, 1);
      expect(stripe.mounts, hasLength(1));
      expect(stripe.destroyed, 0);
    },
  );

  testWidgets(
    'given the fields not mounted yet, when the theme changes, then Stripe is not asked to change and it mounts in the new theme',
    (tester) async {
      final stripe = _stripe()..ready.value = false;
      final mode = await _pumpFields(tester, stripe.fields());

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();
      final updatesBeforeMount = [...stripe.updates];
      stripe.ready.value = true;
      await tester.pumpAndSettle();

      expect(updatesBeforeMount, isEmpty);
      expect(stripe.mounts, [darkAppearance]);
      expect(stripe.updates, isEmpty);
      expect(stripe.hosts, 1);
    },
  );

  testWidgets(
    'given the fields removed, when the theme changes, then Stripe is not asked to change',
    (tester) async {
      final stripe = _stripe();
      final fields = stripe.fields();
      final mode = await _pumpFields(tester, fields);

      fields.dispose();
      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(stripe.mounts, [lightAppearance]);
      expect(stripe.destroyed, 1);
      expect(stripe.updates, isEmpty);
    },
  );

  test('given no browser, when the appearance is changed before anything is mounted, then nothing happens', () {
    final bridge = createStripeBridge(ScriptLoader());

    expect(() => bridge.updateAppearance(darkAppearance), returnsNormally);
  });
}
