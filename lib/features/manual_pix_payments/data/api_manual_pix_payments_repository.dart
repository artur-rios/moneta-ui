import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/manual_pix_payments.dart';

final manualPixPaymentsRepositoryProvider =
    Provider<ManualPixPaymentsRepository>(
      (ref) => ApiManualPixPaymentsRepository(ref.watch(apiProvider)),
    );

/// [ManualPixPaymentsRepository] over the generated client.
class ApiManualPixPaymentsRepository implements ManualPixPaymentsRepository {
  ApiManualPixPaymentsRepository(this._api);

  final api.Api _api;

  @override
  Future<ManualPixPayments> list(String sellerId) async {
    final found = (await _api.manualPixPayments.manualPixPaymentsList(
      sellerId: sellerId,
    )).data;
    return ManualPixPayments(
      payments: [
        for (final payment
            in found?.payments ?? const <api.ManualPixPaymentView>[])
          ManualPixPayment(
            id: payment.id ?? '',
            amount: payment.amount ?? 0,
            currency: payment.currency ?? '',
            reference: payment.reference ?? '',
            createdAt: payment.createdAt ?? DateTime.utc(1970),
            customerName: payment.customerName,
            customerEmail: payment.customerEmail,
            productName: payment.productName,
            checkoutEnded:
                payment.checkoutState == api.CheckoutState.expired ||
                payment.checkoutState == api.CheckoutState.canceled,
          ),
      ],
      more: found?.more ?? false,
    );
  }

  @override
  Future<ManualPixAnswer> confirm(String sellerId, String paymentId) => _answer(
    () => _api.manualPixPayments.manualPixPaymentsConfirm(
      sellerId: sellerId,
      id: paymentId,
    ),
  );

  @override
  Future<ManualPixAnswer> reject(String sellerId, String paymentId) => _answer(
    () => _api.manualPixPayments.manualPixPaymentsReject(
      sellerId: sellerId,
      id: paymentId,
    ),
  );

  /// The API's answer to a confirmation or a rejection: 403 for a Viewer or a suspended seller (AF-03, AF-07), 404
  /// for a payment that is not the seller's (AF-04), 409 for one already answered (AF-05).
  static Future<ManualPixAnswer> _answer(
    Future<api.ManualPixPaymentCommandOutputDataOutput$Response> Function()
    call,
  ) async {
    try {
      final payment = (await call()).data?.payment;
      return ManualPixAnswered(
        returnOutsideMoneta: payment?.returnOutsideMoneta ?? false,
      );
    } on Object catch (error) {
      return switch (ApiFailure.from(error).status) {
        403 => const ManualPixAnswerForbidden(),
        404 || 409 => const ManualPixAlreadyAnswered(),
        _ => const ManualPixAnswerUnavailable(),
      };
    }
  }
}
