import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_api_client/api.dart' as api;
import 'package:moneta_ui/features/customers/data/api_customers_repository.dart';
import 'package:moneta_ui/shared/cancellation.dart';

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
}
