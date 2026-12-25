import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';
import 'package:moneta_ui/shared/leave.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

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
      cardFieldsProvider.overrideWithValue((company) => _CardFields()),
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

void main() {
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
