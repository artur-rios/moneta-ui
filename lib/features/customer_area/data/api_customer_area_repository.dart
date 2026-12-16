import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../../shared/session/customer_session.dart';
import '../../checkout/domain/checkout.dart';
import '../domain/bill_payment.dart';
import '../domain/cancellation.dart';
import '../domain/card_setup.dart';
import '../domain/customer_records.dart';
import '../domain/customer_refund.dart';
import '../domain/plan_change.dart';
import '../domain/session_opening.dart';

final customerAreaRepositoryProvider = Provider<CustomerAreaRepository>(
  (ref) => ApiCustomerAreaRepository(ref.watch(apiProvider)),
);

/// [CustomerAreaRepository] over the generated client.
class ApiCustomerAreaRepository implements CustomerAreaRepository {
  ApiCustomerAreaRepository(this._api);

  final api.Api _api;

  @override
  Future<SessionOpening> openSession(String token) async {
    try {
      final data = (await _api.customerArea.customerAreaOpenSession(
        body: api.OpenCustomerSessionCommand(token: token),
      )).data;
      if (data?.token == null ||
          data?.customerId == null ||
          data?.sellerId == null ||
          data?.sellerName == null) {
        return const OpeningUnavailable();
      }
      return SessionOpened(
        CustomerSession(
          token: data!.token!,
          customerId: data.customerId!,
          customerName: data.customerName,
          customerEmail: data.customerEmail,
          sellerId: data.sellerId!,
          sellerName: data.sellerName!,
          returnUrl: data.returnUrl,
        ),
      );
    } on Object catch (error) {
      return ApiFailure.from(error).status == 410
          ? const LinkRefused()
          : const OpeningUnavailable();
    }
  }

  @override
  Future<LinkRequestOutcome> requestLink(String sellerId, String email) async {
    try {
      await _api.customerArea.customerAreaRequestLink(
        sellerId: sellerId,
        body: api.RequestSessionLinkCommand(email: email),
      );
      return LinkRequestOutcome.sent;
    } on Object catch (error) {
      return switch (ApiFailure.from(error).status) {
        400 => LinkRequestOutcome.invalidEmail,
        429 => LinkRequestOutcome.tooMany,
        _ => LinkRequestOutcome.unavailable,
      };
    }
  }

  @override
  Future<List<CustomerSubscription>> subscriptions() async {
    final data =
        (await _api.customerAreaRecords.customerAreaRecordsSubscriptions())
            .data;
    return [
      for (final view in data ?? const <api.CustomerSubscriptionView>[])
        CustomerSubscription(
          id: view.id ?? '',
          state: view.state?.toJson() ?? '',
          productName: view.productName ?? '',
          currency: view.currency ?? 'BRL',
          unitAmount: view.unitAmount,
          interval: view.interval?.toJson(),
          perSeat: view.perSeat ?? false,
          quantity: view.quantity ?? 1,
          couponCode: view.couponCode,
          nextChargeAt: view.nextChargeAt,
          nextChargeAmount: view.nextChargeAmount,
          scheduledChange: switch (view.scheduledChange) {
            final change? when change.at != null => ScheduledChange(
              productName: change.productName ?? '',
              unitAmount: change.unitAmount,
              interval: change.interval?.toJson(),
              quantity: change.quantity ?? 1,
              at: change.at!,
            ),
            _ => null,
          },
          defaultMethod: _method(view.defaultMethod),
          backupMethod: _method(view.backupMethod),
          currentPeriodEnd: view.currentPeriodEnd,
          cancelAtPeriodEnd: view.cancelAtPeriodEnd ?? false,
        ),
    ];
  }

  static CustomerMethod? _method(api.CustomerMethodView? view) => view == null
      ? null
      : CustomerMethod(
          id: view.id ?? '',
          kind: view.kind?.toJson() ?? '',
          cardBrand: view.cardBrand,
          cardLast4: view.cardLast4,
          cardExpiry: view.cardExpiry,
          usable: view.state?.toJson() == 'Usable',
        );

  @override
  Future<List<CustomerBill>> bills() async {
    final data =
        (await _api.customerAreaRecords.customerAreaRecordsBills()).data;
    return [
      for (final view in data ?? const <api.CustomerBillView>[])
        if (view.dueAt != null)
          CustomerBill(
            id: view.id ?? '',
            state: view.state?.toJson() ?? '',
            currency: view.currency ?? 'BRL',
            total: view.total ?? 0,
            dueAt: view.dueAt!,
            payable: view.payable ?? false,
            receiptId: view.receiptId,
            receiptNumber: view.receiptNumber,
            payments: [
              for (final payment
                  in view.payments ?? const <api.CustomerPaymentView>[])
                if (payment.createdAt != null)
                  CustomerPayment(
                    id: payment.id ?? '',
                    state: payment.state?.toJson() ?? '',
                    createdAt: payment.createdAt!,
                    method: payment.method?.toJson() ?? '',
                    cardBrand: payment.cardBrand,
                    cardLast4: payment.cardLast4,
                    refunds: [
                      for (final refund
                          in payment.refunds ??
                              const <api.CustomerRefundView>[])
                        if (refund.createdAt != null)
                          CustomerRefund(
                            amount: refund.amount ?? 0,
                            state: refund.state?.toJson() ?? '',
                            createdAt: refund.createdAt!,
                          ),
                    ],
                    refundOption: payment.refundOption?.toJson(),
                  ),
            ],
          ),
    ];
  }

  @override
  Future<CustomerReceipt?> receipt(String receiptId) async {
    try {
      final view = (await _api.customerAreaRecords.customerAreaRecordsReceipt(
        id: receiptId,
      )).data;
      final content = view?.content;
      final bill = content?.bill;
      if (view?.number == null || bill?.paidAt == null) {
        return null;
      }
      return CustomerReceipt(
        number: view!.number!,
        sellerName: content?.seller?.name ?? '',
        sellerTaxNumber: content?.seller?.taxNumber,
        customerName: content?.customer?.name ?? content?.customer?.email ?? '',
        customerTaxNumber: content?.customer?.taxNumber,
        currency: bill!.currency ?? 'BRL',
        total: bill.total ?? 0,
        paidAt: bill.paidAt!,
        lines: [
          for (final line in bill.lines ?? const <api.ReceiptLine>[])
            ReceiptLine(
              description: line.description ?? '',
              quantity: line.quantity ?? 1,
              amount: line.amount ?? 0,
            ),
        ],
        cardBrand: content?.payment?.cardBrand,
        cardLast4: content?.payment?.cardLast4,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<CustomerDetails> details() async => _details(
    (await _api.customerAreaRecords.customerAreaRecordsDetails()).data,
  );

  static CustomerDetails _details(api.CustomerDetailsView? view) =>
      CustomerDetails(
        name: view?.name,
        email: view?.email,
        billingCountry: view?.billingCountry ?? '',
        taxNumber: view?.taxNumber,
      );

  /// AF-02: the API's refusals, by the field they name.
  static const _problems = {
    'Your name is required, at most 200 characters.': DetailsProblem.name,
    'Choose a known billing country.': DetailsProblem.country,
    'This CPF or CNPJ is not valid.': DetailsProblem.taxNumberInvalid,
    'Your CPF or CNPJ is required.': DetailsProblem.taxNumberMissing,
  };

  @override
  Future<DetailsSaving> saveDetails({
    required String name,
    required String billingCountry,
    String? taxNumber,
  }) async {
    try {
      final data =
          (await _api.customerAreaRecords.customerAreaRecordsSaveDetails(
            body: api.UpdateCustomerDetailsCommand(
              name: name,
              billingCountry: billingCountry,
              taxNumber: taxNumber,
            ),
          )).data;
      return DetailsSaved(_details(data));
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      if (failure.status == 400) {
        for (final message in failure.errors) {
          if (_problems[message] case final problem?) {
            return DetailsRefused(problem);
          }
        }
      }
      return const DetailsUnavailable();
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _api.customerAreaRecords.customerAreaRecordsEndSession();
    } on Object {
      // The session ends here regardless; one the API could not end runs out after 30 idle minutes.
    }
  }

  @override
  Future<List<PriceOption>> changePrices(String subscriptionId) async {
    final data = (await _api.customerAreaRecords.customerAreaRecordsPrices(
      id: subscriptionId,
    )).data;
    return [
      for (final view in data ?? const <api.CustomerPriceOption>[])
        PriceOption(
          id: view.id ?? '',
          productName: view.productName ?? '',
          interval: view.interval?.toJson() ?? 'Monthly',
          amount: view.amount ?? 0,
          currency: view.currency ?? 'BRL',
          perSeat: view.perSeat ?? false,
          current: view.current ?? false,
        ),
    ];
  }

  /// The API's answers to a change, by the text it gives (UC-28).
  static const _outcomes = <String, PlanChangeOutcome>{
    'The change is scheduled for the next renewal.': ChangeScheduled(),
    'The subscription keeps its terms, and no change is scheduled.':
        ChangeKept(),
    'The change applies once its payment is confirmed.': ChangeWaiting(),
  };

  static const _changeProblems = <String, ChangeProblem>{
    'The card could not be charged for the change, so nothing changed. Try again, or choose another card.':
        ChangeProblem.declined,
    'The subscription has no card to charge for the change. Add one in the customer area, then try again.':
        ChangeProblem.noCard,
    'The quantity must be at least 1, and 1 on a price that is not per seat.':
        ChangeProblem.quantity,
    'This price is archived, is not a plan\'s, or has no amount in the subscription\'s currency.':
        ChangeProblem.priceUnavailable,
    'A suspended or canceled subscription cannot be changed; a suspended one is paid first.':
        ChangeProblem.closed,
    'A change is waiting for its payment to be confirmed. Try again shortly.':
        ChangeProblem.waiting,
  };

  @override
  Future<PlanChangeOutcome> changePlan(
    String subscriptionId, {
    required String priceId,
    required int quantity,
  }) async {
    try {
      final answer = await _api.customerAreaRecords.customerAreaRecordsChange(
        id: subscriptionId,
        body: api.ChangeCustomerSubscriptionCommand(
          priceId: priceId,
          quantity: quantity,
        ),
      );
      for (final message in answer.messages ?? const <String>[]) {
        if (_outcomes[message] case final outcome?) {
          return outcome;
        }
      }
      return ChangeApplied(answer.data?.bill?.total);
    } on Object catch (error) {
      for (final message in ApiFailure.from(error).errors) {
        if (_changeProblems[message] case final problem?) {
          return ChangeRefused(problem);
        }
      }
      return const ChangeUnavailable();
    }
  }

  static const _refundProblems = <String, CustomerRefundProblem>{
    'This payment is not refunded automatically: 7 days have passed, or it was paid outside a payment company. Ask the seller.':
        CustomerRefundProblem.askSeller,
    'This payment is disputed with your bank, so it cannot be refunded here.':
        CustomerRefundProblem.disputed,
    'This payment was already refunded.': CustomerRefundProblem.alreadyRefunded,
    'A payment of this subscription is being confirmed. Try again in a few minutes.':
        CustomerRefundProblem.settling,
  };

  @override
  Future<CustomerRefundOutcome> refundPayment(String paymentId) async {
    try {
      final answer = await _api.customerAreaRecords.customerAreaRecordsRefund(
        id: paymentId,
      );
      return answer.data?.refund?.state?.toJson() == 'Pending'
          ? const CustomerRefundProcessing()
          : const CustomerRefundDone();
    } on Object catch (error) {
      // The generated client accepts only the first success status of an operation whose answers share one schema:
      // 202, the company confirming the refund, arrives here.
      if (error is DioException && error.response?.statusCode == 202) {
        return const CustomerRefundProcessing();
      }
      final failure = ApiFailure.from(error);
      for (final message in failure.errors) {
        if (_refundProblems[message] case final problem?) {
          return CustomerRefundRefused(problem);
        }
      }
      return failure.status == 422
          ? const CustomerRefundRefused(CustomerRefundProblem.declined)
          : const CustomerRefundUnavailable();
    }
  }

  static const _cancellationProblems = <String, CancellationProblem>{
    'This subscription is canceled and cannot be changed; the customer buys again through a new checkout.':
        CancellationProblem.alreadyCanceled,
    'This subscription has no cancellation to undo, or its period has already ended.':
        CancellationProblem.nothingToUndo,
    'A payment of this subscription is being confirmed. Try again in a few minutes.':
        CancellationProblem.settling,
  };

  @override
  Future<CancellationOutcome> cancelSubscription(
    String subscriptionId, {
    required bool immediately,
  }) => _cancellation(() async {
    final view = (await _api.customerAreaRecords.customerAreaRecordsCancel(
      id: subscriptionId,
      body: api.CancelCustomerSubscriptionCommand(
        timing: immediately
            ? api.CancelTiming.immediately
            : api.CancelTiming.atPeriodEnd,
      ),
    )).data?.subscription;
    return switch ((view?.state?.toJson(), view?.currentPeriodEnd)) {
      (final state, final end?) when state != 'Canceled' => CancelScheduled(
        end,
      ),
      _ => const CanceledNow(),
    };
  });

  @override
  Future<CancellationOutcome> undoCancellation(String subscriptionId) =>
      _cancellation(() async {
        await _api.customerAreaRecords.customerAreaRecordsUncancel(
          id: subscriptionId,
        );
        return const CancellationUndone();
      });

  Future<CancellationOutcome> _cancellation(
    Future<CancellationOutcome> Function() ask,
  ) async {
    try {
      return await ask();
    } on Object catch (error) {
      for (final message in ApiFailure.from(error).errors) {
        if (_cancellationProblems[message] case final problem?) {
          return CancellationRefused(problem);
        }
      }
      return const CancellationUnavailable();
    }
  }

  /// moneta-api's `BillPaymentMessages` the customer area tells apart.
  static const _savedCardProblems = <String, SavedCardProblem>{
    'The card was declined. Try another card.': SavedCardProblem.declined,
    "Your bank asks you to confirm this card. Pay by typing the card's details instead.":
        SavedCardProblem.needsDetails,
    'A payment of this bill is being confirmed. Try again in a few minutes.':
        SavedCardProblem.settling,
    'This bill is paid; nothing is left to pay.': SavedCardProblem.notPayable,
    "This bill can no longer be paid: its subscription was canceled. Buy again from the seller's app.":
        SavedCardProblem.notPayable,
    'This bill is not overdue; it is charged on its own.':
        SavedCardProblem.notPayable,
  };

  @override
  Future<SavedCardPayment> payBill(String billId, String methodId) async {
    try {
      final answer = await _api.customerAreaRecords.customerAreaRecordsPayBill(
        id: billId,
        body: api.PayCustomerBillCommand(methodId: methodId),
      );
      return answer.data?.bill?.state?.toJson() == 'Paid'
          ? const SavedCardPaid()
          : const SavedCardWaiting();
    } on Object catch (error) {
      for (final message in ApiFailure.from(error).errors) {
        if (_savedCardProblems[message] case final problem?) {
          return SavedCardRefused(problem);
        }
      }
      return const SavedCardUnavailable();
    }
  }

  @override
  Future<List<CustomerMethod>> methods() async => [
    for (final view
        in (await _api.customerAreaMethods.customerAreaMethodsMethods()).data ??
            const <api.CustomerMethodView>[])
      ?_method(view),
  ];

  @override
  Future<CardSetupAnswer> startCardSetup(String subscriptionId) => _setup(
    () => _api.customerAreaMethods.customerAreaMethodsStartSetup(
      body: api.StartMethodSetupCommand(subscriptionId: subscriptionId),
    ),
  );

  @override
  Future<CardSetupAnswer> prepareSetupCard(String setupId) => _setup(
    () => _api.customerAreaMethods.customerAreaMethodsPrepareCardEntry(
      id: setupId,
    ),
  );

  @override
  Future<CardSetupAnswer> saveCard(String setupId, String entryToken) => _setup(
    () => _api.customerAreaMethods.customerAreaMethodsSaveCard(
      body: api.SaveCardCommand(setupId: setupId, entryToken: entryToken),
    ),
  );

  @override
  Future<CardSetupAnswer> refreshCardSetup(String setupId) => _setup(
    () => _api.customerAreaMethods.customerAreaMethodsRefresh(id: setupId),
  );

  /// moneta-api's `PaymentMethodMessages` the page tells apart.
  static const _setupProblems = <String, CardSetupProblem>{
    'No subscription of yours has that identifier.': CardSetupProblem.notFound,
    'No card being added of yours has that identifier.':
        CardSetupProblem.notFound,
    "This subscription is canceled; its payment methods no longer change.":
        CardSetupProblem.canceled,
    'This card is already saved.': CardSetupProblem.alreadySaved,
    "The seller takes no card payments in this subscription's currency.":
        CardSetupProblem.cardNotOffered,
    'Load the card fields before saving the card.':
        CardSetupProblem.cardAccountFailed,
    'The card was declined. Try another card.': CardSetupProblem.declined,
    'A card issued in Brazil pays in BRL only, so it cannot pay this subscription. Use a card issued elsewhere.':
        CardSetupProblem.cardCurrencyMismatch,
    'The payment company could not take your card. Enter it again.':
        CardSetupProblem.cardAccountFailed,
    'Card payment is unavailable right now. Try again later.':
        CardSetupProblem.cardUnavailable,
  };

  static const _setupProcessing = 'The card is being confirmed.';

  Future<CardSetupAnswer> _setup(
    Future<api.MethodSetupCommandOutputDataOutput$Response> Function() call,
  ) async {
    try {
      final answer = await call();
      final data = answer.data;
      return CardSetupAnswer(
        setupId: data?.setup?.id,
        saved: _method(data?.setup?.method),
        cardEntry: switch (data?.cardEntry) {
          final entry? => CardEntry(
            company: entry.company ?? '',
            clientKey: entry.clientKey ?? '',
            clientData: entry.clientData ?? const {},
            mode: entry.mode ?? '',
            amount: entry.amount ?? 0,
            currency: entry.currency ?? '',
          ),
          null => null,
        },
        customerAction: data?.customerAction,
        processing: answer.messages?.contains(_setupProcessing) ?? false,
      );
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      for (final message in failure.errors) {
        if (_setupProblems[message] case final problem?) {
          return CardSetupAnswer(problem: problem);
        }
      }
      return CardSetupAnswer(
        problem: failure.status == 401
            ? CardSetupProblem.sessionEnded
            : CardSetupProblem.unreachable,
      );
    }
  }

  static const _choiceProblems = <String, MethodChoiceProblem>{
    'The backup payment method must differ from the default.':
        MethodChoiceProblem.backupSameAsDefault,
    'A card issued in Brazil pays in BRL only: choose another card for this subscription.':
        MethodChoiceProblem.brazilianCard,
    "This card was saved through an account that takes no payments in this subscription's currency.":
        MethodChoiceProblem.currencyNotTaken,
    'This payment method can no longer be charged; choose another.':
        MethodChoiceProblem.unusable,
    "This subscription is canceled; its payment methods no longer change.":
        MethodChoiceProblem.canceled,
  };

  @override
  Future<MethodChoice> chooseMethods(
    String subscriptionId, {
    required String defaultMethodId,
    String? backupMethodId,
  }) async {
    try {
      await _api.customerAreaMethods.customerAreaMethodsChooseMethods(
        id: subscriptionId,
        body: api.ChooseSubscriptionMethodsCommand(
          defaultMethodId: defaultMethodId,
          backupMethodId: backupMethodId,
        ),
      );
      return const MethodsChosen();
    } on Object catch (error) {
      for (final message in ApiFailure.from(error).errors) {
        if (_choiceProblems[message] case final problem?) {
          return MethodsRefused(problem);
        }
      }
      return const MethodsUnavailable();
    }
  }

  @override
  Future<MethodRemoval> removeMethod(String methodId) async {
    try {
      await _api.customerAreaMethods.customerAreaMethodsRemoveMethod(
        id: methodId,
      );
      return MethodRemoval.removed;
    } on Object catch (error) {
      return switch (ApiFailure.from(error).status) {
        404 => MethodRemoval.notFound,
        401 => MethodRemoval.sessionEnded,
        _ => MethodRemoval.unavailable,
      };
    }
  }
}
