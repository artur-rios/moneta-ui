import '../../checkout/domain/checkout.dart';

/// An overdue bill as its page shows it (UC-30): what it is for, its lines and total, and whether it can be paid. It
/// shows nothing of the customer.
class BillPage {
  const BillPage({
    required this.id,
    required this.state,
    required this.payable,
    required this.sellerName,
    required this.productName,
    required this.currency,
    required this.total,
    required this.dueAt,
    required this.lines,
    this.periodStart,
    this.periodEnd,
  });

  final String id;

  /// `Open`, `Paid` or `Void`.
  final String state;

  /// Open, and its subscription past due or suspended: the customer may pay it here.
  final bool payable;
  final String sellerName;
  final String productName;
  final String currency;
  final int total;
  final DateTime dueAt;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final List<BillLine> lines;
}

/// One line of a bill.
class BillLine {
  const BillLine({
    required this.description,
    required this.quantity,
    required this.amount,
  });

  final String description;
  final int quantity;
  final int amount;
}

/// Why the API did not do what the page asked.
enum BillProblem {
  /// No bill has the link's identifier.
  notFound,

  /// AF-01: the bill is paid.
  alreadyPaid,

  /// AF-02: the bill is void, its subscription canceled.
  noLongerPayable,

  /// The bill is not overdue: it is charged on its own.
  notOverdue,

  /// A payment of the bill is being confirmed.
  settling,

  /// The seller takes no card in the bill's currency.
  cardNotOffered,

  /// The seller cannot take payments.
  sellerCannotTakePayments,

  /// AF-04: the company did not take the card; the fields come from the next account.
  cardAccountFailed,

  /// No company can show its fields.
  cardUnavailable,

  /// AF-03: the card was declined; another may be tried.
  declined,

  /// A card issued in Brazil pays in reais only.
  cardCurrencyMismatch,

  /// The API could not be reached.
  unreachable,
}

/// What the API answered: the bill as it now stands, the card fields to show, the bank's step, or a problem.
class BillAnswer {
  const BillAnswer({
    this.page,
    this.cardEntry,
    this.customerAction,
    this.processing = false,
    this.problem,
  });

  final BillPage? page;
  final CardEntry? cardEntry;
  final String? customerAction;

  /// The payment is being confirmed by the company.
  final bool processing;
  final BillProblem? problem;
}

/// The bill page's API (UC-30), open to anyone holding the pay link.
abstract interface class BillRepository {
  Future<BillAnswer> load(String billId);

  /// Step 2: the card fields of the first card account that has not failed the bill.
  Future<BillAnswer> prepareCard(String billId);

  /// Steps 3 and 4: pays with the card the fields gave.
  Future<BillAnswer> pay(String billId, String entryToken);

  /// Reads the payment again, once back from the bank's step.
  Future<BillAnswer> refresh(String billId);
}
