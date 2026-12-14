import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../../shared/session/customer_session.dart';
import '../domain/customer_records.dart';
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
        ),
    ];
  }

  static CustomerMethod? _method(api.CustomerMethodView? view) => view == null
      ? null
      : CustomerMethod(
          kind: view.kind?.toJson() ?? '',
          cardBrand: view.cardBrand,
          cardLast4: view.cardLast4,
          cardExpiry: view.cardExpiry,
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
            payments: [
              for (final payment
                  in view.payments ?? const <api.CustomerPaymentView>[])
                if (payment.createdAt != null)
                  CustomerPayment(
                    state: payment.state?.toJson() ?? '',
                    createdAt: payment.createdAt!,
                    method: payment.method?.toJson() ?? '',
                    cardBrand: payment.cardBrand,
                    cardLast4: payment.cardLast4,
                  ),
            ],
          ),
    ];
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
}
