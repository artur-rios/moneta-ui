import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
const _api = '/api/sellers/$_seller';
const _page = '/sellers/$_seller/customers/c-1';
const _change = 'POST $_api/subscriptions/sub-1/change';

const _changed = 'The change applies now.';
const _scheduled = 'The change is scheduled for the next renewal.';
const _kept = 'The subscription keeps its terms, and no change is scheduled.';
const _waiting = 'The change applies once its payment is confirmed.';
const _couponSet = 'The coupon applies from the next bill.';
const _couponRemoved = 'The subscription has no coupon.';
const _roleForbids = 'Your role in this seller does not allow this.';

Map<String, Object?> _subscription({
  String state = 'Active',
  String? couponCode,
  Map<String, Object?>? scheduledChange,
}) => {
  'id': 'sub-1',
  'productName': 'Pro',
  'state': state,
  'priceId': 'p-1',
  'currency': 'BRL',
  'unitAmount': 1000,
  'interval': 'Monthly',
  'perSeat': true,
  'quantity': 2,
  'couponCode': couponCode,
  'currentPeriodStart': '2027-03-10T12:00:00Z',
  'currentPeriodEnd': '2027-04-10T12:00:00Z',
  'cancelAtPeriodEnd': false,
  'scheduledChange': scheduledChange,
};

const _basicScheduled = <String, Object?>{
  'priceId': 'p-0',
  'productName': 'Basic',
  'unitAmount': 500,
  'interval': 'Monthly',
  'quantity': 2,
  'at': '2027-04-10T12:00:00Z',
};

Map<String, Object?> _price(
  String id,
  int brl, {
  String interval = 'Monthly',
  bool perSeat = true,
}) => {
  'id': id,
  'productId': 'prod',
  'amountBrl': brl,
  'amountUsd': null,
  'interval': interval,
  'trialDays': null,
  'perSeat': perSeat,
  'usedAt': null,
  'archivedAt': null,
};

Map<String, Object?> _answer({int? charged}) => {
  'subscription': {
    'id': 'sub-1',
    'customerId': 'c-1',
    'priceId': 'p-2',
    'quantity': 2,
    'couponCode': null,
    'currency': 'BRL',
    'state': 'Active',
    'givesAccess': true,
    'currentPeriodStart': '2027-03-10T12:00:00Z',
    'currentPeriodEnd': '2027-04-10T12:00:00Z',
    'trialEnd': null,
    'cancelAtPeriodEnd': false,
    'canceledAt': null,
    'suspendedAt': null,
    'scheduledPriceId': null,
    'scheduledQuantity': null,
    'metadata': <String, String>{},
  },
  'bill': charged == null
      ? null
      : {
          'id': 'b-2',
          'customerId': 'c-1',
          'subscriptionId': 'sub-1',
          'reason': 'Change',
          'currency': 'BRL',
          'total': charged,
          'dueAt': '2027-03-25T12:00:00Z',
          'state': 'Paid',
          'paidAt': '2027-03-25T12:00:00Z',
          'periodStart': '2027-03-25T12:00:00Z',
          'periodEnd': '2027-04-10T12:00:00Z',
          'lines': <Object?>[],
        },
};

FakeApi _fake({
  String role = 'Admin',
  String sellerState = 'Active',
  String state = 'Active',
  String? couponCode,
  Map<String, Object?>? scheduledChange,
}) => FakeApi()
  ..on(
    'GET /api/me/sellers',
    FakeResponse(
      200,
      envelope({
        'sellers': [
          membership(_seller, 'Alpha', role: role, state: sellerState),
        ],
      }),
    ),
  )
  ..on(
    'GET $_api/customers/c-1',
    FakeResponse(
      200,
      envelope({
        'id': 'c-1',
        'email': 'ada@example.com',
        'name': 'Ada Lovelace',
        'billingCountry': 'BR',
        'reference': null,
        'createdAt': '2026-12-10T10:00:00Z',
        'deletedAt': null,
        'taxNumber': null,
        'subscriptions': [
          _subscription(
            state: state,
            couponCode: couponCode,
            scheduledChange: scheduledChange,
          ),
        ],
        'bills': <Object?>[],
      }),
    ),
  )
  ..on(
    'GET $_api/products',
    FakeResponse(
      200,
      envelope({
        'products': [
          {
            'id': 'prod-1',
            'name': 'Pro',
            'description': null,
            'kind': 'Plan',
            'archivedAt': null,
            'prices': [_price('p-1', 1000)],
          },
          {
            'id': 'prod-2',
            'name': 'Max',
            'description': null,
            'kind': 'Plan',
            'archivedAt': null,
            'prices': [_price('p-2', 2000)],
          },
          {
            'id': 'prod-0',
            'name': 'Basic',
            'description': null,
            'kind': 'Plan',
            'archivedAt': null,
            'prices': [_price('p-0', 500, perSeat: false)],
          },
        ],
      }),
    ),
  );

FakeApi _answering(
  FakeApi api,
  int status, {
  List<String> messages = const [],
  List<String> errors = const [],
  int? charged,
}) => api
  ..on(
    _change,
    FakeResponse(
      status,
      envelope(
        errors.isEmpty ? _answer(charged: charged) : null,
        messages: messages,
        errors: errors,
      ),
    ),
  );

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  Locale locale = const Locale('en', 'US'),
}) => pumpApp(
  tester,
  api,
  at: _page,
  session: testSession(role: SessionRole.member),
  locale: locale,
);

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String option) async {
  await _tap(tester, 'seller-change-price');
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

Object? _sent(FakeApi api) =>
    api.requests.singleWhere((request) => request.method == 'POST').body;

int _reads(FakeApi api) => api.requests
    .where((r) => r.method == 'GET' && r.path == '$_api/customers/c-1')
    .length;

/// UC-28 from the seller area: an Owner or Admin changes a customer's plan, seats or coupon on UC-40's customer page.
void main() {
  testWidgets(
    'given a subscription with a coupon and a scheduled change, when a member opens the customer, then its terms and the change show',
    (tester) async {
      await _open(
        tester,
        _fake(
          role: 'Viewer',
          couponCode: 'WELCOME',
          scheduledChange: _basicScheduled,
        ),
      );

      expect(
        find.text('R\$10.00 a month · 2 seats · coupon WELCOME'),
        findsOneWidget,
      );
      expect(
        find.text('From 4/10/2027: Basic, R\$5.00 a month · 2 seats'),
        findsOneWidget,
      );
    },
  );

  for (final (role, sellerState) in [
    ('Viewer', 'Active'),
    ('Owner', 'Suspended'),
  ]) {
    testWidgets(
      'given a $role of an $sellerState seller, when they open the customer, then no change of plan is offered',
      (tester) async {
        await _open(tester, _fake(role: role, sellerState: sellerState));

        expect(
          find.byKey(const Key('subscription-change-sub-1')),
          findsNothing,
        );
      },
    );
  }

  for (final state in ['Suspended', 'Canceled']) {
    testWidgets(
      'given a $state subscription, when an Admin opens the customer, then no change of plan is offered',
      (tester) async {
        await _open(tester, _fake(state: state));

        expect(
          find.byKey(const Key('subscription-change-sub-1')),
          findsNothing,
        );
      },
    );
  }

  for (final (role, state) in [('Owner', 'Trialing'), ('Admin', 'PastDue')]) {
    testWidgets(
      'given a $state subscription, when an $role opens the customer, then a change of plan is offered',
      (tester) async {
        await _open(tester, _fake(role: role, state: state));

        expect(
          find.byKey(const Key('subscription-change-sub-1')),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets(
    'given an Admin, when they open the change, then the seller\'s plans in the currency show and the charge is explained',
    (tester) async {
      await _open(tester, _fake());

      await _tap(tester, 'subscription-change-sub-1');

      expect(find.text('Pro, R\$10.00 a month (current)'), findsOneWidget);
      expect(
        find.text(
          'A higher price or more seats applies now: the customer\'s default card is charged for the rest of the '
          'period, prorated. A lower price or fewer seats applies at the next renewal. A coupon applies from the '
          'next bill.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('seller-change-remove-coupon')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'given an Admin, when they move to a dearer plan, then the price and seats are sent, the charge is said and the page read again',
    (tester) async {
      final api = _answering(_fake(), 200, messages: [_changed], charged: 1500);
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      await _choose(tester, 'Max, R\$20.00 a month');
      await tester.enterText(find.byKey(const Key('seller-change-seats')), '3');
      await _tap(tester, 'seller-change-confirm');

      expect(_sent(api), {'priceId': 'p-2', 'quantity': 3});
      expect(find.byKey(const Key('seller-change-confirm')), findsNothing);
      expect(
        find.text(
          'The change applies now, and the customer\'s card was charged R\$15.00.',
        ),
        findsOneWidget,
      );
      expect(_reads(api), 2);
    },
  );

  testWidgets(
    'given an Admin, when they move to a cheaper plan, then the change is scheduled for the renewal\'s date',
    (tester) async {
      final api = _answering(_fake(), 200, messages: [_scheduled]);
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      await _choose(tester, 'Basic, R\$5.00 a month');
      expect(find.byKey(const Key('seller-change-seats')), findsNothing);
      await _tap(tester, 'seller-change-confirm');

      expect(_sent(api), {'priceId': 'p-0', 'quantity': 1});
      expect(
        find.text('The change applies at the renewal on 4/10/2027.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a charge being confirmed, when the API answers 202, then the member is told the change waits for it',
    (tester) async {
      final api = _answering(_fake(), 202, messages: [_waiting], charged: 1500);
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      await _choose(tester, 'Max, R\$20.00 a month');
      await _tap(tester, 'seller-change-confirm');

      expect(
        find.text(
          'The card\'s payment is being confirmed; the change applies once it is.',
        ),
        findsOneWidget,
      );
      expect(_reads(api), 2);
    },
  );

  testWidgets(
    'given a coupon code alone, when an Admin confirms, then only the code is sent and the coupon is said to apply',
    (tester) async {
      final api = _answering(_fake(), 200, messages: [_couponSet]);
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      await tester.enterText(
        find.byKey(const Key('seller-change-coupon')),
        ' save10 ',
      );
      await _tap(tester, 'seller-change-confirm');

      expect(_sent(api), {'couponCode': 'save10'});
      expect(
        find.text('The coupon applies from the next bill.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a subscription with a coupon, when an Admin removes it, then removeCoupon alone is sent and the removal said',
    (tester) async {
      final api = _answering(
        _fake(couponCode: 'WELCOME'),
        200,
        messages: [_couponRemoved],
      );
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      await _tap(tester, 'seller-change-remove-coupon');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('seller-change-coupon')))
            .enabled,
        isFalse,
      );
      await _tap(tester, 'seller-change-confirm');

      expect(_sent(api), {'removeCoupon': true});
      expect(find.text('The coupon was removed.'), findsOneWidget);
    },
  );

  testWidgets(
    'given a cheaper plan and a coupon, when the API schedules one and sets the other, then both are said',
    (tester) async {
      final api = _answering(_fake(), 200, messages: [_scheduled, _couponSet]);
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      await _choose(tester, 'Basic, R\$5.00 a month');
      await tester.enterText(
        find.byKey(const Key('seller-change-coupon')),
        'SAVE10',
      );
      await _tap(tester, 'seller-change-confirm');

      expect(_sent(api), {
        'priceId': 'p-0',
        'quantity': 1,
        'couponCode': 'SAVE10',
      });
      expect(
        find.text(
          'The change applies at the renewal on 4/10/2027. The coupon applies from the next bill.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given a scheduled change, when an Admin confirms the current terms, then the dialog warns it is dropped and they are sent',
    (tester) async {
      final api = _answering(
        _fake(scheduledChange: _basicScheduled),
        200,
        messages: [_kept],
      );
      await _open(tester, api);

      await _tap(tester, 'subscription-change-sub-1');
      expect(
        find.text(
          'Confirming the current plan and seats cancels the change scheduled for 4/10/2027.',
        ),
        findsOneWidget,
      );
      await _tap(tester, 'seller-change-confirm');

      expect(_sent(api), {'priceId': 'p-1', 'quantity': 2});
      expect(
        find.text(
          'The subscription keeps its terms, and no change is scheduled.',
        ),
        findsOneWidget,
      );
    },
  );

  for (final (status, error, shown) in [
    (
      402,
      'The card could not be charged for the change, so nothing changed. Try again, or choose another card.',
      'The customer\'s card was declined, so nothing changed.',
    ),
    (
      402,
      'The subscription has no card to charge for the change. Add one in the customer area, then try again.',
      'The subscription has no card to charge for this change, so nothing changed. The customer adds one in the '
          'customer area.',
    ),
    (
      422,
      'This price is archived, is not a plan\'s, or has no amount in the subscription\'s currency.',
      'This plan can no longer be chosen.',
    ),
    (400, 'This coupon has expired.', 'This coupon has expired.'),
    (
      400,
      'This coupon does not apply to this product.',
      'This coupon does not apply to this subscription\'s product.',
    ),
    (
      409,
      'A suspended or canceled subscription cannot be changed; a suspended one is paid first.',
      'A suspended or canceled subscription cannot be changed.',
    ),
    (403, _roleForbids, _roleForbids),
  ]) {
    testWidgets(
      'given the API answers $status "$error", when an Admin confirms, then the dialog stays open and says "$shown"',
      (tester) async {
        final api = _answering(_fake(), status, errors: [error]);
        await _open(tester, api);

        await _tap(tester, 'subscription-change-sub-1');
        await _choose(tester, 'Max, R\$20.00 a month');
        await _tap(tester, 'seller-change-confirm');

        expect(
          find.descendant(
            of: find.byKey(const Key('seller-change-error')),
            matchRoot: true,
            matching: find.text(shown),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('seller-change-confirm')), findsOneWidget);
        expect(_reads(api), 1);
      },
    );
  }

  testWidgets(
    'given the area in Portuguese, when the coupon is used up, then the refusal is said in Portuguese',
    (tester) async {
      final api = _answering(
        _fake(),
        400,
        errors: ['This coupon has been used up.'],
      );
      await _open(tester, api, locale: const Locale('pt', 'BR'));

      await _tap(tester, 'subscription-change-sub-1');
      await tester.enterText(
        find.byKey(const Key('seller-change-coupon')),
        'SAVE10',
      );
      await _tap(tester, 'seller-change-confirm');

      expect(find.text('Este cupom já foi todo usado.'), findsOneWidget);
    },
  );

  testWidgets(
    'given the area in Portuguese, when a cheaper plan is scheduled, then it is said in Portuguese',
    (tester) async {
      final api = _answering(_fake(), 200, messages: [_scheduled]);
      await _open(tester, api, locale: const Locale('pt', 'BR'));

      await _tap(tester, 'subscription-change-sub-1');
      await _tap(tester, 'seller-change-price');
      await tester.tap(find.textContaining('Basic, R\$').last);
      await tester.pumpAndSettle();
      await _tap(tester, 'seller-change-confirm');

      expect(
        find.text('A mudança vale a partir da renovação em 10/04/2027.'),
        findsOneWidget,
      );
    },
  );
}
