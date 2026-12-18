import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../../shared/cancellation.dart';
import '../../../shared/cancellation_api.dart';
import '../../../shared/plan_change.dart';
import '../../../shared/plan_change_api.dart';
import '../domain/customers.dart';

final customersRepositoryProvider = Provider<CustomersRepository>(
  (ref) => ApiCustomersRepository(ref.watch(apiProvider)),
);

/// [CustomersRepository] over the generated client.
class ApiCustomersRepository implements CustomersRepository {
  ApiCustomersRepository(this._api);

  final api.Api _api;

  static final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Future<List<SellerCustomer>> search(String sellerId, {String? search}) async {
    final data = (await _api.sellerCustomers.sellerCustomersSearch(
      sellerId: sellerId,
      search: search,
    )).data;
    return [
      for (final view in data ?? const <api.SellerCustomerView>[])
        SellerCustomer(
          id: view.id ?? '',
          email: view.email,
          name: view.name,
          billingCountry: view.billingCountry ?? '',
          reference: view.reference,
          createdAt: view.createdAt ?? _epoch,
          deletedAt: view.deletedAt,
        ),
    ];
  }

  @override
  Future<CustomerPage> customer(String sellerId, String customerId) async {
    final view = (await _api.sellerCustomers.sellerCustomersGet(
      sellerId: sellerId,
      id: customerId,
    )).data;
    if (view == null) {
      throw const ApiFailure(0);
    }
    return CustomerPage(
      customer: SellerCustomer(
        id: view.id ?? '',
        email: view.email,
        name: view.name,
        billingCountry: view.billingCountry ?? '',
        reference: view.reference,
        createdAt: view.createdAt ?? _epoch,
        deletedAt: view.deletedAt,
      ),
      taxNumber: view.taxNumber,
      subscriptions: [
        for (final subscription
            in view.subscriptions ?? const <api.CustomerSubscriptionView>[])
          CustomerPageSubscription(
            id: subscription.id ?? '',
            productName: subscription.productName ?? '',
            state: subscription.state?.toJson() ?? '',
            priceId: subscription.priceId ?? '',
            currency: subscription.currency ?? 'BRL',
            unitAmount: subscription.unitAmount,
            interval: subscription.interval?.toJson(),
            perSeat: subscription.perSeat ?? false,
            quantity: subscription.quantity ?? 1,
            couponCode: subscription.couponCode,
            scheduledChange: scheduledChangeFrom(subscription.scheduledChange),
            currentPeriodEnd: subscription.currentPeriodEnd,
            cancelAtPeriodEnd: subscription.cancelAtPeriodEnd ?? false,
          ),
      ],
      bills: [
        for (final bill in view.bills ?? const <api.CustomerBillView>[])
          CustomerPageBill(
            id: bill.id ?? '',
            state: bill.state?.toJson() ?? '',
            currency: bill.currency ?? 'BRL',
            total: bill.total ?? 0,
            dueAt: bill.dueAt ?? _epoch,
            payments: [
              for (final payment
                  in bill.payments ?? const <api.CustomerPaymentView>[])
                CustomerPagePayment(
                  id: payment.id ?? '',
                  state: payment.state?.toJson() ?? '',
                  amount: payment.amount ?? 0,
                  createdAt: payment.createdAt ?? _epoch,
                  cardBrand: payment.cardBrand,
                  cardLast4: payment.cardLast4,
                  refunds: [
                    for (final refund
                        in payment.refunds ?? const <api.CustomerRefundView>[])
                      CustomerPageRefund(
                        amount: refund.amount ?? 0,
                        state: refund.state?.toJson() ?? '',
                        createdAt: refund.createdAt ?? _epoch,
                      ),
                  ],
                ),
            ],
          ),
      ],
    );
  }

  @override
  Future<String?> export(String sellerId, String customerId) async {
    try {
      final exported = await _api.sellerCustomers.sellerCustomersExport(
        sellerId: sellerId,
        id: customerId,
      );
      return const JsonEncoder.withIndent('  ').convert(exported.toJson());
    } on Object {
      return null;
    }
  }

  @override
  Future<String?> erase(String sellerId, String customerId) async {
    try {
      await _api.sellerCustomers.sellerCustomersErase(
        sellerId: sellerId,
        id: customerId,
      );
      return null;
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty ? '' : failure.errors.join('\n');
    }
  }

  @override
  Future<RefundOutcome> refund(
    String sellerId,
    String paymentId, {
    int? amount,
  }) async {
    try {
      final answer = await _api.sellerPayments.sellerPaymentsRefund(
        sellerId: sellerId,
        id: paymentId,
        body: api.RefundPaymentCommand(amount: amount),
      );
      return answer.data?.refund?.state?.toJson() == 'Pending'
          ? const RefundProcessing()
          : const RefundDone();
    } on Object catch (error) {
      // The generated client accepts only the first success status of an operation whose answers share one schema:
      // 202, the company confirming the refund, arrives here. Its events settle it.
      if (error is DioException && error.response?.statusCode == 202) {
        return const RefundProcessing();
      }
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty || failure.status == 503
          ? const RefundUnavailable()
          : RefundRefused(failure.errors.join('\n'));
    }
  }

  @override
  Future<List<PriceOption>> changePrices(
    String sellerId, {
    required String currency,
    required String currentPriceId,
  }) async {
    final data = (await _api.products.productsList(sellerId: sellerId)).data;
    return [
      for (final product in data?.products ?? const <api.ProductView>[])
        if (product.kind?.toJson() == 'Plan' && product.archivedAt == null)
          for (final price in product.prices ?? const <api.PriceView>[])
            if ((
                  price.archivedAt,
                  price.interval?.toJson(),
                  currency == 'USD' ? price.amountUsd : price.amountBrl,
                )
                case (null, final interval?, final amount?))
              PriceOption(
                id: price.id ?? '',
                productName: product.name ?? '',
                interval: interval,
                amount: amount,
                currency: currency,
                perSeat: price.perSeat ?? false,
                current: price.id == currentPriceId,
              ),
    ];
  }

  @override
  Future<PlanChangeOutcome> changeSubscription(
    String sellerId,
    String subscriptionId, {
    String? priceId,
    int? quantity,
    String? couponCode,
    bool removeCoupon = false,
  }) => askPlanChange(
    () => _api.sellerSubscriptions.sellerSubscriptionsChange(
      sellerId: sellerId,
      id: subscriptionId,
      body: api.ChangeSellerSubscriptionCommand(
        priceId: priceId,
        quantity: quantity,
        couponCode: couponCode,
        removeCoupon: removeCoupon ? true : null,
      ),
    ),
  );

  @override
  Future<CancellationOutcome> cancelSubscription(
    String sellerId,
    String subscriptionId, {
    required bool immediately,
  }) => askCancellation(
    () => _api.sellerSubscriptions.sellerSubscriptionsCancel(
      sellerId: sellerId,
      id: subscriptionId,
      body: api.CancelSellerSubscriptionCommand(
        timing: immediately
            ? api.CancelTiming.immediately
            : api.CancelTiming.atPeriodEnd,
      ),
    ),
  );

  @override
  Future<CancellationOutcome> undoCancellation(
    String sellerId,
    String subscriptionId,
  ) => askUndoCancellation(
    () => _api.sellerSubscriptions.sellerSubscriptionsUncancel(
      sellerId: sellerId,
      id: subscriptionId,
    ),
  );
}
