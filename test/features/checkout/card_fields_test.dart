import 'package:flutter/foundation.dart';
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
import '../../support/pump_app.dart';

const _id = 'c0ffee00-0000-4000-8000-000000000001';
const _api = '/api/checkouts/$_id';

/// Stripe's side, as the page sees it: what it was asked to mount, and every appearance it was given since.
class _FakeBridge implements StripeBridge {
  final mounts = <Map<String, Object?>>[];
  final updates = <Map<String, Object?>>[];
  var destroyed = 0;

  @override
  Future<void> mount(
    Object host,
    CardEntry entry,
    String locale,
    Map<String, Object?> appearance,
  ) async => mounts.add(appearance);

  @override
  void updateAppearance(Map<String, Object?> appearance) =>
      updates.add(appearance);

  @override
  Future<String> createConfirmationToken() async => 'ctoken';

  @override
  Future<void> handleNextAction(String clientSecret) async {}

  @override
  void destroy() => destroyed++;
}

/// The page element Stripe mounts into, created once [ready] is true, as the browser creates the real one after
/// the first frame.
class _Host extends StatefulWidget {
  const _Host({required this.onCreated, required this.ready});

  final void Function(Object element) onCreated;
  final ValueListenable<bool> ready;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var _created = false;

  @override
  void initState() {
    super.initState();
    widget.ready.addListener(_create);
    WidgetsBinding.instance.addPostFrameCallback((_) => _create());
  }

  @override
  void dispose() {
    widget.ready.removeListener(_create);
    super.dispose();
  }

  void _create() {
    if (!_created && widget.ready.value && mounted) {
      _created = true;
      widget.onCreated(Object());
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

const _entry = CardEntry(
  company: 'stripe',
  clientKey: 'pk_test_1',
  clientData: {'mode': 'payment', 'currency': 'brl', 'amount': '1000'},
  mode: 'PayAndSave',
  amount: 1000,
  currency: 'BRL',
);

StripeCardFields _fields(_FakeBridge bridge, ValueListenable<bool> ready) =>
    StripeCardFields(
      bridge,
      host: (onCreated) => _Host(onCreated: onCreated, ready: ready),
    );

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
      final bridge = _FakeBridge();
      final ready = ValueNotifier(true);
      addTearDown(ready.dispose);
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
          cardFieldsProvider.overrideWithValue(
            (company) => _fields(bridge, ready),
          ),
        ],
      );
      await tester.ensureVisible(find.byKey(const Key('checkout-pay-by-card')));
      await tester.tap(find.byKey(const Key('checkout-pay-by-card')));
      await tester.pumpAndSettle();
      final mountedWith = [...bridge.mounts];

      await container.read(themeModeProvider.notifier).choose(ThemeMode.dark);
      await tester.pumpAndSettle();

      expect(mountedWith, [lightAppearance]);
      expect(bridge.updates, [darkAppearance]);
      expect(bridge.mounts, hasLength(1));
      expect(bridge.destroyed, 0);
    },
  );

  testWidgets(
    'given the fields not mounted yet, when the theme changes, then Stripe is not asked to change and it mounts in the new theme',
    (tester) async {
      final bridge = _FakeBridge();
      final ready = ValueNotifier(false);
      addTearDown(ready.dispose);
      final mode = await _pumpFields(tester, _fields(bridge, ready));

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();
      final updatesBeforeMount = [...bridge.updates];
      ready.value = true;
      await tester.pumpAndSettle();

      expect(updatesBeforeMount, isEmpty);
      expect(bridge.mounts, [darkAppearance]);
      expect(bridge.updates, isEmpty);
    },
  );

  testWidgets(
    'given the fields removed, when the theme changes, then Stripe is not asked to change',
    (tester) async {
      final bridge = _FakeBridge();
      final ready = ValueNotifier(true);
      addTearDown(ready.dispose);
      final fields = _fields(bridge, ready);
      final mode = await _pumpFields(tester, fields);

      fields.dispose();
      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(bridge.mounts, [lightAppearance]);
      expect(bridge.destroyed, 1);
      expect(bridge.updates, isEmpty);
    },
  );

  test('given no browser, when the appearance is changed before anything is mounted, then nothing happens', () {
    final bridge = createStripeBridge(ScriptLoader());

    expect(() => bridge.updateAppearance(darkAppearance), returnsNormally);
  });
}
