import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/checkout.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => ApiCheckoutRepository(ref.watch(apiProvider)),
);

/// The API's answers the page tells apart, as moneta-api's `CheckoutPageMessages` and `CheckoutMessages` word them.
abstract final class CheckoutMessages {
  static const notFound = 'This checkout does not exist.';
  static const processing = 'Your payment is being confirmed.';
  static const declined = 'The card was declined. Try another card.';
  static const cardCurrencyMismatch =
      'A card issued in Brazil pays in BRL only: choose Brazil as your billing country.';
  static const cardAccountFailed =
      'The payment company could not take your card. Enter it again.';
  static const cardUnavailable =
      'Card payment is unavailable right now. Try again later.';
  static const noAmountInCurrency =
      'This product cannot be bought from your country.';
  static const cardNotOffered =
      'Card payment is not offered for this currency.';
  static const sellerCannotTakePayments =
      'This seller cannot take payments now.';
  static const manualPixNotOffered = 'Pix is not offered for this checkout.';
  static const nameInvalid = 'Your name is required, at most 200 characters.';
  static const countryInvalid = 'Choose a known billing country.';
  static const taxNumberRequired = 'Your CPF or CNPJ is required.';
  static const taxNumberInvalid = 'This CPF or CNPJ is not valid.';
  static const emailInvalid =
      'The email must be a valid address of at most 254 characters.';
  static const emailFixed =
      "This checkout's email was given by the app and cannot be changed.";
  static const emailCodeRequired =
      'Confirm your email with the code we sent to it first.';
  static const emailCodeMissing = 'Type the code we sent to your email.';
  static const emailCodeWrong = 'This code is not right.';
  static const emailCodeSpent = 'This code no longer works: ask for a new one.';
  static const tooManyCodes =
      'Too many codes were sent to this email; try again later.';
}

/// [CheckoutRepository] over the generated client. Every answer, a refusal included, carries the page as it stands.
class ApiCheckoutRepository implements CheckoutRepository {
  ApiCheckoutRepository(this._api);

  final api.Api _api;

  api.CheckoutPageClient get _page => _api.checkoutPage;

  @override
  Future<CheckoutAnswer> load(String checkoutId) => _ask(() async {
    final answer = await _page.checkoutPageGet(id: checkoutId);
    return (answer.data?.checkout, null, null, answer.messages);
  });

  @override
  Future<CheckoutAnswer> setCustomer(
    String checkoutId, {
    required String email,
    required String name,
    required String country,
    String? taxNumber,
  }) => _command(
    () => _page.checkoutPageSetCustomer(
      id: checkoutId,
      body: api.SetCheckoutCustomerCommand(
        email: email,
        name: name,
        billingCountry: country,
        taxNumber: taxNumber,
      ),
    ),
  );

  @override
  Future<CheckoutAnswer> confirmEmail(String checkoutId, String code) =>
      _command(
        () => _page.checkoutPageConfirmEmail(
          id: checkoutId,
          body: api.ConfirmCheckoutEmailCommand(code: code),
        ),
      );

  @override
  Future<CheckoutAnswer> applyCoupon(String checkoutId, String code) =>
      _command(
        () => _page.checkoutPageApplyCoupon(
          id: checkoutId,
          body: api.ApplyCheckoutCouponCommand(code: code),
        ),
      );

  @override
  Future<CheckoutAnswer> removeCoupon(String checkoutId) =>
      _command(() => _page.checkoutPageRemoveCoupon(id: checkoutId));

  @override
  Future<CheckoutAnswer> prepareCard(String checkoutId) =>
      _command(() => _page.checkoutPagePrepareCardEntry(id: checkoutId));

  @override
  Future<CheckoutAnswer> pay(String checkoutId, String entryToken) => _command(
    () => _page.checkoutPagePay(
      id: checkoutId,
      body: api.PayCheckoutCommand(entryToken: entryToken),
    ),
  );

  @override
  Future<CheckoutAnswer> payByManualPix(String checkoutId) => _command(
    () => _page.checkoutPagePay(
      id: checkoutId,
      body: const api.PayCheckoutCommand(method: api.PaymentKind.manualPix),
    ),
  );

  @override
  Future<CheckoutAnswer> refresh(String checkoutId) =>
      _command(() => _page.checkoutPageRefresh(id: checkoutId));

  Future<CheckoutAnswer> _command(
    Future<api.CheckoutPageCommandOutputDataOutput$Response> Function() call,
  ) => _ask(() async {
    final answer = await call();
    return (
      answer.data?.checkout,
      answer.data?.cardEntry,
      answer.data?.customerAction,
      answer.messages,
    );
  });

  Future<CheckoutAnswer> _ask(
    Future<(api.CheckoutPageView?, api.CardEntryView?, String?, List<String>?)>
    Function()
    call,
  ) async {
    try {
      final (view, entry, action, messages) = await call();
      return CheckoutAnswer(
        page: _pageOf(view),
        cardEntry: _entryOf(entry),
        customerAction: action,
        processing: messages?.contains(CheckoutMessages.processing) ?? false,
      );
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      final (problem, fields) = _problemOf(failure);
      return CheckoutAnswer(
        page: _pageOf(_viewIn(error)),
        problem: problem,
        fields: fields,
      );
    }
  }

  /// The page a refusal still carries, when it carries one.
  static api.CheckoutPageView? _viewIn(Object error) {
    if (error is! DioException) {
      return null;
    }
    final body = error.response?.data;
    final data = body is Map<String, Object?> ? body['data'] : null;
    final checkout = data is Map<String, Object?> ? data['checkout'] : null;
    return checkout is Map<String, Object?>
        ? api.CheckoutPageView.fromJson(checkout)
        : null;
  }

  static (CheckoutProblem, Set<CheckoutField>) _problemOf(ApiFailure failure) {
    const fieldErrors = {
      CheckoutMessages.emailInvalid: CheckoutField.email,
      CheckoutMessages.nameInvalid: CheckoutField.name,
      CheckoutMessages.countryInvalid: CheckoutField.country,
      CheckoutMessages.taxNumberRequired: CheckoutField.taxNumberMissing,
      CheckoutMessages.taxNumberInvalid: CheckoutField.taxNumberInvalid,
    };
    final fields = {for (final error in failure.errors) ?fieldErrors[error]};
    if (fields.isNotEmpty) {
      return (CheckoutProblem.invalid, fields);
    }

    final problem = switch (failure) {
      ApiFailure(status: 0) => CheckoutProblem.unreachable,
      ApiFailure(status: 404) => CheckoutProblem.notFound,
      _ when failure.has(CheckoutMessages.cardCurrencyMismatch) =>
        CheckoutProblem.cardCurrencyMismatch,
      ApiFailure(status: 402) => CheckoutProblem.declined,
      _ when failure.has(CheckoutMessages.cardAccountFailed) =>
        CheckoutProblem.cardAccountFailed,
      _ when failure.has(CheckoutMessages.cardUnavailable) =>
        CheckoutProblem.cardUnavailable,
      _ when failure.has(CheckoutMessages.sellerCannotTakePayments) =>
        CheckoutProblem.sellerCannotTakePayments,
      _ when failure.has(CheckoutMessages.noAmountInCurrency) =>
        CheckoutProblem.noAmountInCurrency,
      _ when failure.has(CheckoutMessages.cardNotOffered) =>
        CheckoutProblem.cardNotOffered,
      _ when failure.has(CheckoutMessages.manualPixNotOffered) =>
        CheckoutProblem.pixNotOffered,
      _ when failure.has(CheckoutMessages.emailFixed) =>
        CheckoutProblem.emailFixed,
      _ when failure.has(CheckoutMessages.emailCodeRequired) =>
        CheckoutProblem.emailCodeRequired,
      _
          when failure.has(CheckoutMessages.emailCodeWrong) ||
              failure.has(CheckoutMessages.emailCodeMissing) =>
        CheckoutProblem.emailCodeWrong,
      _ when failure.has(CheckoutMessages.emailCodeSpent) =>
        CheckoutProblem.emailCodeSpent,
      _ when failure.has(CheckoutMessages.tooManyCodes) =>
        CheckoutProblem.tooManyCodes,
      // A coupon refused, or coupon codes not taken (AF-11).
      ApiFailure(status: 400 || 403) => CheckoutProblem.couponRejected,
      ApiFailure(status: 409) => CheckoutProblem.notPayable,
      _ => CheckoutProblem.unreachable,
    };
    return (problem, const {});
  }

  static CheckoutPage? _pageOf(api.CheckoutPageView? view) {
    if (view == null) {
      return null;
    }
    return CheckoutPage(
      id: view.id ?? '',
      state: _stateOf(view.state),
      sellerName: view.sellerName ?? '',
      sellerSuspended: view.sellerSuspended ?? false,
      productName: view.productName ?? '',
      productDescription: view.productDescription,
      isPlan: view.productKind == api.ProductKind.plan,
      interval: view.interval?.toJson(),
      trialDays: view.trialDays,
      quantity: view.quantity ?? 1,
      amounts: {
        for (final amount in view.amounts ?? <api.AppAmount>[])
          if (amount.currency != null && amount.amount != null)
            amount.currency!: amount.amount!,
      },
      couponCode: view.couponCode,
      currency: view.currency,
      subtotal: view.subtotal,
      discount: view.discount,
      total: view.total,
      email: view.email,
      emailFixed: view.emailFixed ?? false,
      emailCodeSent: view.emailCodeSent ?? false,
      emailCodeTriesLeft: view.emailCodeTriesLeft,
      customerName: view.customerName,
      billingCountry: view.billingCountry,
      taxNumberRequired: view.taxNumberRequired ?? false,
      couponCodesAllowed: view.couponCodesAllowed ?? false,
      cardOffered: view.methods?.contains(api.PaymentMethodKind.card) ?? false,
      manualPixOffered: view.manualPixOffered ?? false,
      manualPix: switch (view.manualPix) {
        api.ManualPixChargeView(
          :final code?,
          :final reference?,
          :final amount?,
        ) =>
          ManualPixCharge(code: code, reference: reference, amount: amount),
        _ => null,
      },
      failureCode: view.failureCode,
      successUrl: view.successUrl ?? '',
      cancelUrl: view.cancelUrl ?? '',
    );
  }

  static CheckoutStatus _stateOf(api.CheckoutState? state) => switch (state) {
    api.CheckoutState.processing => CheckoutStatus.processing,
    api.CheckoutState.paid => CheckoutStatus.paid,
    api.CheckoutState.failed => CheckoutStatus.failed,
    api.CheckoutState.expired => CheckoutStatus.expired,
    api.CheckoutState.canceled => CheckoutStatus.canceled,
    _ => CheckoutStatus.open,
  };

  static CardEntry? _entryOf(api.CardEntryView? view) => view == null
      ? null
      : CardEntry(
          company: view.company ?? '',
          clientKey: view.clientKey ?? '',
          clientData: view.clientData ?? const {},
          mode: view.mode ?? '',
          amount: view.amount ?? 0,
          currency: view.currency ?? '',
        );
}
