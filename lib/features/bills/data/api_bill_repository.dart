import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../checkout/domain/checkout.dart';
import '../domain/bill_page.dart';

final billRepositoryProvider = Provider<BillRepository>(
  (ref) => ApiBillRepository(ref.watch(apiProvider)),
);

/// The API's answers the page tells apart, as moneta-api's `BillPaymentMessages` word them.
abstract final class BillMessages {
  static const processing = 'The payment is being confirmed.';
  static const alreadyPaid = 'This bill is paid; nothing is left to pay.';
  static const noLongerPayable =
      "This bill can no longer be paid: its subscription was canceled. Buy again from the seller's app.";
  static const notOverdue =
      'This bill is not overdue; it is charged on its own.';
  static const sellerCannotTakePayments =
      'The seller cannot take payments right now.';
  static const settling =
      'A payment of this bill is being confirmed. Try again in a few minutes.';
  static const cardNotOffered =
      "The seller takes no card payments in this bill's currency.";
  static const cardEntryMissing = 'Load the card fields before paying.';
  static const cardAccountFailed =
      'The payment company could not take your card. Enter it again.';
  static const cardUnavailable =
      'Card payment is unavailable right now. Try again later.';
  static const cardCurrencyMismatch =
      'A card issued in Brazil pays in BRL only. Use a card issued elsewhere.';
}

/// [BillRepository] over the generated client. A refusal carries the bill as it stands when the API sends it.
class ApiBillRepository implements BillRepository {
  ApiBillRepository(this._api);

  final api.Api _api;

  api.BillPageClient get _page => _api.billPage;

  @override
  Future<BillAnswer> load(String billId) => _ask(() async {
    final answer = await _page.billPageGet(id: billId);
    return (answer.data?.bill, null, null, answer.messages);
  });

  @override
  Future<BillAnswer> prepareCard(String billId) =>
      _command(() => _page.billPagePrepareCardEntry(id: billId));

  @override
  Future<BillAnswer> pay(String billId, String entryToken) => _command(
    () => _page.billPagePay(
      id: billId,
      body: api.PayBillCommand(entryToken: entryToken),
    ),
  );

  @override
  Future<BillAnswer> refresh(String billId) =>
      _command(() => _page.billPageRefresh(id: billId));

  Future<BillAnswer> _command(
    Future<api.BillPageCommandOutputDataOutput$Response> Function() call,
  ) => _ask(() async {
    final answer = await call();
    return (
      answer.data?.bill,
      answer.data?.cardEntry,
      answer.data?.customerAction,
      answer.messages,
    );
  });

  Future<BillAnswer> _ask(
    Future<(api.BillPageView?, api.CardEntryView?, String?, List<String>?)>
    Function()
    call,
  ) async {
    try {
      final (view, entry, action, messages) = await call();
      return BillAnswer(
        page: pageOf(view),
        cardEntry: _entryOf(entry),
        customerAction: action,
        processing: messages?.contains(BillMessages.processing) ?? false,
      );
    } on Object catch (error) {
      return BillAnswer(
        page: pageOf(_viewIn(error)),
        problem: _problemOf(ApiFailure.from(error)),
      );
    }
  }

  /// The bill a refusal still carries, when it carries one.
  static api.BillPageView? _viewIn(Object error) {
    if (error is! DioException) {
      return null;
    }
    final body = error.response?.data;
    final data = body is Map<String, Object?> ? body['data'] : null;
    final bill = data is Map<String, Object?> ? data['bill'] : null;
    return bill is Map<String, Object?>
        ? api.BillPageView.fromJson(bill)
        : null;
  }

  static BillProblem _problemOf(ApiFailure failure) => switch (failure) {
    ApiFailure(status: 0) => BillProblem.unreachable,
    ApiFailure(status: 404) => BillProblem.notFound,
    _ when failure.has(BillMessages.cardCurrencyMismatch) =>
      BillProblem.cardCurrencyMismatch,
    ApiFailure(status: 402) => BillProblem.declined,
    _ when failure.has(BillMessages.alreadyPaid) => BillProblem.alreadyPaid,
    _ when failure.has(BillMessages.noLongerPayable) =>
      BillProblem.noLongerPayable,
    _ when failure.has(BillMessages.notOverdue) => BillProblem.notOverdue,
    _ when failure.has(BillMessages.settling) => BillProblem.settling,
    _ when failure.has(BillMessages.cardNotOffered) =>
      BillProblem.cardNotOffered,
    _ when failure.has(BillMessages.sellerCannotTakePayments) =>
      BillProblem.sellerCannotTakePayments,
    // The fields were not loaded, or the company did not act: they are loaded again.
    _
        when failure.has(BillMessages.cardAccountFailed) ||
            failure.has(BillMessages.cardEntryMissing) =>
      BillProblem.cardAccountFailed,
    _ when failure.has(BillMessages.cardUnavailable) =>
      BillProblem.cardUnavailable,
    _ => BillProblem.unreachable,
  };

  /// The bill page of [view], or null.
  static BillPage? pageOf(api.BillPageView? view) => view == null
      ? null
      : BillPage(
          id: view.id ?? '',
          state: view.state?.toJson() ?? '',
          payable: view.payable ?? false,
          sellerName: view.sellerName ?? '',
          productName: view.productName ?? '',
          currency: view.currency ?? '',
          total: view.total ?? 0,
          dueAt: view.dueAt ?? DateTime.now(),
          periodStart: view.periodStart,
          periodEnd: view.periodEnd,
          lines: [
            for (final line in view.lines ?? const <api.AppBillLine>[])
              BillLine(
                description: line.description ?? '',
                quantity: line.quantity ?? 1,
                amount: line.amount ?? 0,
              ),
          ],
        );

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
