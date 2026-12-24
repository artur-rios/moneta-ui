import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_api_client/api.dart' as api;
import 'package:moneta_ui/features/customers/data/api_customers_repository.dart';
import 'package:moneta_ui/shared/cancellation.dart';
import 'package:moneta_ui/shared/plan_change.dart';

import '../../support/fake_api.dart';

const _seller = 's-1';
const _subscriptions = '/api/sellers/$_seller/subscriptions';

const _alreadyCanceled =
    'This subscription is canceled and cannot be changed; the customer buys again through a new checkout.';
const _nothingToUndo =
    'This subscription has no cancellation to undo, or its period has already ended.';
const _settling =
    'A payment of this subscription is being confirmed. Try again in a few minutes.';
const _roleForbids = 'Your role in this seller does not allow this.';
const _notFound = 'This subscription does not exist.';

Map<String, Object?> _answer({
  String state = 'Active',
  bool cancelAtPeriodEnd = false,
}) => {
  'subscription': {
    'id': 'sub-1',
    'customerId': 'c-1',
    'priceId': 'p-1',
    'quantity': 1,
    'couponCode': null,
    'currency': 'BRL',
    'state': state,
    'givesAccess': state != 'Canceled',
    'currentPeriodStart': '2027-03-10T12:00:00Z',
    'currentPeriodEnd': '2027-04-10T12:00:00Z',
    'trialEnd': null,
    'cancelAtPeriodEnd': cancelAtPeriodEnd,
    'canceledAt': null,
    'suspendedAt': null,
    'scheduledPriceId': null,
    'scheduledQuantity': null,
    'metadata': <String, String>{},
  },
  'bill': null,
};

const _changed = 'The change applies now.';
const _scheduled = 'The change is scheduled for the next renewal.';
const _waiting = 'The change applies once its payment is confirmed.';
const _couponSet = 'The coupon applies from the next bill.';
const _couponRemoved = 'The subscription has no coupon.';
const _declined =
    'The card could not be charged for the change, so nothing changed. Try again, or choose another card.';

Map<String, Object?> _price(
  String id, {
  int? brl,
  int? usd,
  String? interval = 'Monthly',
  bool perSeat = false,
  String? archivedAt,
}) => {
  'id': id,
  'productId': 'prod',
  'amountBrl': brl,
  'amountUsd': usd,
  'interval': interval,
  'trialDays': null,
  'perSeat': perSeat,
  'usedAt': null,
  'archivedAt': archivedAt,
};

Map<String, Object?> _product(
  String name,
  List<Map<String, Object?>> prices, {
  String kind = 'Plan',
  String? archivedAt,
}) => {
  'id': 'prod-$name',
  'name': name,
  'description': null,
  'kind': kind,
  'archivedAt': archivedAt,
  'prices': prices,
};

Map<String, Object?> _bill(int total, {String state = 'Paid'}) => {
  'id': 'b-2',
  'customerId': 'c-1',
  'subscriptionId': 'sub-1',
  'reason': 'Change',
  'currency': 'BRL',
  'total': total,
  'dueAt': '2027-03-25T12:00:00Z',
  'state': state,
  'paidAt': null,
  'periodStart': '2027-03-25T12:00:00Z',
  'periodEnd': '2027-04-10T12:00:00Z',
  'lines': <Object?>[],
};

FakeApi _changeAnswer(
  int status, {
  List<String> messages = const [],
  List<String> errors = const [],
  Map<String, Object?>? bill,
}) => FakeApi()
  ..on(
    'POST $_subscriptions/sub-1/change',
    FakeResponse(
      status,
      envelope(
        errors.isEmpty ? {..._answer(), 'bill': bill} : null,
        messages: messages,
        errors: errors,
      ),
    ),
  );

ApiCustomersRepository _repository(FakeApi fake) => ApiCustomersRepository(
  api.Api(
    Dio(BaseOptions(baseUrl: 'http://api.test'))..httpClientAdapter = fake,
  ),
);

/// UC-29 from the seller area, and the subscriptions UC-40's customer page reads.
void main() {
  test('given a subscription canceling at its period end, when the customer page is read, then its period end and flag are kept', () async {
    final fake = FakeApi()
      ..on(
        'GET /api/sellers/$_seller/customers/c-1',
        FakeResponse(
          200,
          envelope({
            'id': 'c-1',
            'email': 'ada@example.com',
            'name': 'Ada',
            'billingCountry': 'BR',
            'createdAt': '2026-12-10T10:00:00Z',
            'subscriptions': [
              {
                'id': 'sub-1',
                'productName': 'Pro',
                'state': 'Active',
                'currentPeriodEnd': '2027-04-10T12:00:00Z',
                'cancelAtPeriodEnd': true,
              },
              {'id': 'sub-2', 'productName': 'Basic', 'state': 'Canceled'},
            ],
            'bills': <Object?>[],
          }),
        ),
      );

    final page = await _repository(fake).customer(_seller, 'c-1');

    final [pending, canceled] = page.subscriptions;
    expect(
      (pending.currentPeriodEnd, pending.cancelAtPeriodEnd),
      (DateTime.utc(2027, 4, 10, 12), true),
    );
    expect((pending.cancelable, pending.cancellationPending), (true, true));
    expect(
      (canceled.currentPeriodEnd, canceled.cancelAtPeriodEnd),
      (null, false),
    );
    expect((canceled.cancelable, canceled.cancellationPending), (false, false));
  });

  test('given an active subscription, when an Admin cancels it at the period end, then the timing is sent and the end date said', () async {
    final fake = FakeApi()
      ..on(
        'POST $_subscriptions/sub-1/cancel',
        FakeResponse(200, envelope(_answer(cancelAtPeriodEnd: true))),
      );

    final outcome = await _repository(fake)
        .cancelSubscription(_seller, 'sub-1', immediately: false);

    expect(fake.requests.single.body, {'timing': 'AtPeriodEnd'});
    expect(
      outcome,
      isA<CancelScheduled>().having(
        (scheduled) => scheduled.endsAt,
        'endsAt',
        DateTime.utc(2027, 4, 10, 12),
      ),
    );
  });

  test('given an active subscription, when an Owner cancels it now, then Immediately is sent and it is canceled', () async {
    final fake = FakeApi()
      ..on(
        'POST $_subscriptions/sub-1/cancel',
        FakeResponse(200, envelope(_answer(state: 'Canceled'))),
      );

    final outcome = await _repository(fake)
        .cancelSubscription(_seller, 'sub-1', immediately: true);

    expect(fake.requests.single.body, {'timing': 'Immediately'});
    expect(outcome, isA<CanceledNow>());
  });

  test('given a pending cancellation, when an Admin undoes it, then the API is asked and it is undone', () async {
    final fake = FakeApi()
      ..on(
        'POST $_subscriptions/sub-1/uncancel',
        FakeResponse(200, envelope(_answer())),
      );

    final outcome = await _repository(fake).undoCancellation(_seller, 'sub-1');

    expect(fake.requests.single.path, '$_subscriptions/sub-1/uncancel');
    expect(outcome, isA<CancellationUndone>());
  });

  for (final (message, problem) in [
    (_alreadyCanceled, CancellationProblem.alreadyCanceled),
    (_nothingToUndo, CancellationProblem.nothingToUndo),
    (_settling, CancellationProblem.settling),
  ]) {
    test(
      'given the API answers 409 "$message", when an Admin cancels, then the problem is named',
      () async {
        final fake = FakeApi()
          ..on(
            'POST $_subscriptions/sub-1/cancel',
            FakeResponse(409, envelope(null, errors: [message])),
          );

        final outcome = await _repository(fake)
            .cancelSubscription(_seller, 'sub-1', immediately: true);

        expect(
          outcome,
          isA<CancellationRefused>().having(
            (refused) => refused.problem,
            'problem',
            problem,
          ),
        );
      },
    );
  }

  for (final (status, message) in [(403, _roleForbids), (404, _notFound)]) {
    test(
      'given the API answers $status, when an Admin undoes a cancellation, then its message is kept',
      () async {
        final fake = FakeApi()
          ..on(
            'POST $_subscriptions/sub-1/uncancel',
            FakeResponse(status, envelope(null, errors: [message])),
          );

        final outcome = await _repository(fake)
            .undoCancellation(_seller, 'sub-1');

        expect(
          outcome,
          isA<CancellationDenied>().having(
            (denied) => denied.message,
            'message',
            message,
          ),
        );
      },
    );
  }

  test(
    'given the API is unavailable, when an Admin cancels, then it says so',
    () async {
      final fake = FakeApi()
        ..on(
          'POST $_subscriptions/sub-1/cancel',
          FakeResponse(503, envelope(null, errors: ['Try again later.'])),
        );

      final outcome = await _repository(fake)
          .cancelSubscription(_seller, 'sub-1', immediately: false);

      expect(outcome, isA<CancellationUnavailable>());
    },
  );

  test('given no answer, when an Admin undoes a cancellation, then it is unavailable', () async {
    final outcome = await _repository(FakeApi())
        .undoCancellation(_seller, 'sub-1');

    expect(outcome, isA<CancellationUnavailable>());
  });
  test('given a subscription with its terms, coupon and a scheduled change, when the customer page is read, then they are kept', () async {
    final fake = FakeApi()
      ..on(
        'GET /api/sellers/$_seller/customers/c-1',
        FakeResponse(
          200,
          envelope({
            'id': 'c-1',
            'billingCountry': 'BR',
            'createdAt': '2026-12-10T10:00:00Z',
            'subscriptions': [
              {
                'id': 'sub-1',
                'productName': 'Pro',
                'state': 'Active',
                'priceId': 'p-1',
                'currency': 'USD',
                'unitAmount': 1000,
                'interval': 'Yearly',
                'perSeat': true,
                'quantity': 3,
                'couponCode': 'WELCOME',
                'currentPeriodEnd': '2027-04-10T12:00:00Z',
                'scheduledChange': {
                  'priceId': 'p-0',
                  'productName': 'Basic',
                  'unitAmount': 500,
                  'interval': 'Monthly',
                  'quantity': 2,
                  'at': '2027-04-10T12:00:00Z',
                },
              },
            ],
            'bills': <Object?>[],
          }),
        ),
      );

    final page = await _repository(fake).customer(_seller, 'c-1');

    final subscription = page.subscriptions.single;
    expect(
      (
        subscription.priceId,
        subscription.currency,
        subscription.unitAmount,
        subscription.interval,
        subscription.perSeat,
        subscription.quantity,
        subscription.couponCode,
      ),
      ('p-1', 'USD', 1000, 'Yearly', true, 3, 'WELCOME'),
    );
    final change = subscription.scheduledChange!;
    expect(
      (
        change.productName,
        change.unitAmount,
        change.interval,
        change.quantity,
        change.at,
      ),
      ('Basic', 500, 'Monthly', 2, DateTime.utc(2027, 4, 10, 12)),
    );
  });

  test('given the seller\'s catalogue, when the prices to change to are read, then only plan prices not archived with an amount in the currency are offered', () async {
    final fake = FakeApi()
      ..on(
        'GET /api/sellers/$_seller/products',
        FakeResponse(
          200,
          envelope({
            'products': [
              _product('Pro', [
                _price('p-1', brl: 1000, perSeat: true),
                _price('p-2', brl: 10000, interval: 'Yearly', perSeat: true),
                _price('p-old', brl: 800, archivedAt: '2026-01-01T00:00:00Z'),
                _price('p-usd', usd: 300),
              ]),
              _product('Max', [_price('p-3', brl: 2000, usd: 500)]),
              _product('Old', [
                _price('p-4', brl: 100),
              ], archivedAt: '2026-01-01T00:00:00Z'),
              _product('Book', [
                _price('p-5', brl: 4000, interval: null),
              ], kind: 'OneOff'),
            ],
          }),
        ),
      );

    final options = await _repository(fake)
        .changePrices(_seller, currency: 'BRL', currentPriceId: 'p-1');

    expect(
      [
        for (final o in options)
          (
            o.id,
            o.productName,
            o.interval,
            o.amount,
            o.currency,
            o.perSeat,
            o.current,
          ),
      ],
      [
        ('p-1', 'Pro', 'Monthly', 1000, 'BRL', true, true),
        ('p-2', 'Pro', 'Yearly', 10000, 'BRL', true, false),
        ('p-3', 'Max', 'Monthly', 2000, 'BRL', false, false),
      ],
    );
  });

  test('given a price and seats, when an Admin changes the subscription, then only they are sent and the charge is said', () async {
    final fake = _changeAnswer(200, messages: [_changed], bill: _bill(1500));

    final outcome = await _repository(fake)
        .changeSubscription(_seller, 'sub-1', priceId: 'p-2', quantity: 3);

    expect(fake.requests.single.body, {'priceId': 'p-2', 'quantity': 3});
    expect(
      outcome,
      isA<ChangeApplied>()
          .having((applied) => applied.charged, 'charged', 1500)
          .having((applied) => applied.coupon, 'coupon', isNull),
    );
  });

  test('given a decrease, when an Admin changes the subscription, then it is scheduled for the renewal\'s date', () async {
    final fake = _changeAnswer(200, messages: [_scheduled]);

    final outcome = await _repository(fake)
        .changeSubscription(_seller, 'sub-1', priceId: 'p-0', quantity: 1);

    expect(
      outcome,
      isA<ChangeScheduled>().having(
        (scheduled) => scheduled.at,
        'at',
        DateTime.utc(2027, 4, 10, 12),
      ),
    );
  });

  test('given a charge being confirmed, when the API answers 202, then the change waits for it', () async {
    final fake = _changeAnswer(
      202,
      messages: [_waiting],
      bill: _bill(1500, state: 'Open'),
    );

    final outcome = await _repository(fake)
        .changeSubscription(_seller, 'sub-1', priceId: 'p-2', quantity: 1);

    expect(outcome, isA<ChangeWaiting>());
  });

  test('given a coupon code alone, when an Admin sets it, then only the code is sent and the coupon is set', () async {
    final fake = _changeAnswer(200, messages: [_couponSet]);

    final outcome = await _repository(fake)
        .changeSubscription(_seller, 'sub-1', couponCode: 'SAVE10');

    expect(fake.requests.single.body, {'couponCode': 'SAVE10'});
    expect(
      outcome,
      isA<CouponChanged>().having(
        (changed) => changed.coupon,
        'coupon',
        CouponChange.set,
      ),
    );
  });

  test('given the coupon removed, when an Admin changes the subscription, then removeCoupon is sent and it is gone', () async {
    final fake = _changeAnswer(200, messages: [_couponRemoved]);

    final outcome = await _repository(fake)
        .changeSubscription(_seller, 'sub-1', removeCoupon: true);

    expect(fake.requests.single.body, {'removeCoupon': true});
    expect(
      outcome,
      isA<CouponChanged>().having(
        (changed) => changed.coupon,
        'coupon',
        CouponChange.removed,
      ),
    );
  });

  test('given a price and a coupon, when the API schedules the price and sets the coupon, then both are said', () async {
    final fake = _changeAnswer(200, messages: [_scheduled, _couponSet]);

    final outcome = await _repository(fake).changeSubscription(
      _seller,
      'sub-1',
      priceId: 'p-0',
      quantity: 1,
      couponCode: 'SAVE10',
    );

    expect(fake.requests.single.body, {
      'priceId': 'p-0',
      'quantity': 1,
      'couponCode': 'SAVE10',
    });
    expect(
      outcome,
      isA<ChangeScheduled>().having(
        (scheduled) => scheduled.coupon,
        'coupon',
        CouponChange.set,
      ),
    );
  });

  for (final (status, message, problem) in [
    (402, _declined, ChangeProblem.declined),
    (
      402,
      'The subscription has no card to charge for the change. Add one in the customer area, then try again.',
      ChangeProblem.noCard,
    ),
    (
      400,
      'The quantity must be at least 1, and 1 on a price that is not per seat.',
      ChangeProblem.quantity,
    ),
    (
      422,
      'This price is archived, is not a plan\'s, or has no amount in the subscription\'s currency.',
      ChangeProblem.priceUnavailable,
    ),
    (
      409,
      'A suspended or canceled subscription cannot be changed; a suspended one is paid first.',
      ChangeProblem.closed,
    ),
    (
      409,
      'A change is waiting for its payment to be confirmed. Try again shortly.',
      ChangeProblem.waiting,
    ),
    (400, 'This coupon code does not exist.', ChangeProblem.couponUnknown),
    (400, 'This coupon is archived.', ChangeProblem.couponArchived),
    (400, 'This coupon has expired.', ChangeProblem.couponExpired),
    (400, 'This coupon has been used up.', ChangeProblem.couponUsedUp),
    (
      400,
      'This coupon does not apply to this product.',
      ChangeProblem.couponNotForProduct,
    ),
    (
      400,
      "This coupon's amount is in another currency than the subscription's.",
      ChangeProblem.couponCurrency,
    ),
    (400, "Give the coupon's code.", ChangeProblem.couponRequired),
    (400, 'Name a price, a quantity or both.', ChangeProblem.nothingToChange),
  ]) {
    test(
      'given the API answers $status "$message", when an Admin changes the subscription, then the problem is named',
      () async {
        final fake = _changeAnswer(status, errors: [message]);

        final outcome = await _repository(fake)
            .changeSubscription(_seller, 'sub-1', priceId: 'p-2', quantity: 1);

        expect(
          outcome,
          isA<ChangeRefused>().having(
            (refused) => refused.problem,
            'problem',
            problem,
          ),
        );
      },
    );
  }

  for (final (status, message) in [
    (403, _roleForbids),
    (403, 'This seller is suspended.'),
    (404, _notFound),
    (404, 'This price does not exist.'),
  ]) {
    test(
      'given the API answers $status "$message", when an Admin changes the subscription, then its message is kept',
      () async {
        final fake = _changeAnswer(status, errors: [message]);

        final outcome = await _repository(fake)
            .changeSubscription(_seller, 'sub-1', priceId: 'p-2', quantity: 1);

        expect(
          outcome,
          isA<ChangeDenied>().having(
            (denied) => denied.message,
            'message',
            message,
          ),
        );
      },
    );
  }

  test('given the API is unavailable, when an Admin changes the subscription, then it says so', () async {
    final fake = _changeAnswer(503, errors: ['Try again later.']);

    final outcome = await _repository(fake)
        .changeSubscription(_seller, 'sub-1', couponCode: 'SAVE10');

    expect(outcome, isA<ChangeUnavailable>());
  });
}
