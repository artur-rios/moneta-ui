/// A saved payment method as its customer sees it (FR-CA-04).
class CustomerMethod {
  const CustomerMethod({
    required this.id,
    required this.kind,
    this.cardBrand,
    this.cardLast4,
    this.cardExpiry,
    this.usable = true,
  });

  final String id;

  /// `Card` or `PayPal` (`Pix` later).
  final String kind;
  final String? cardBrand;
  final String? cardLast4;

  /// `YYYY-MM`.
  final String? cardExpiry;

  /// Not reported revoked or no longer chargeable (FR-PM-09).
  final bool usable;
}

/// The change a subscription takes at its next renewal.
class ScheduledChange {
  const ScheduledChange({
    required this.productName,
    required this.unitAmount,
    required this.interval,
    required this.quantity,
    required this.at,
  });

  final String productName;
  final int? unitAmount;
  final String? interval;
  final int quantity;
  final DateTime at;
}

/// UC-39 step 1: a subscription in the customer area.
class CustomerSubscription {
  const CustomerSubscription({
    required this.id,
    required this.state,
    required this.productName,
    required this.currency,
    required this.unitAmount,
    required this.interval,
    required this.perSeat,
    required this.quantity,
    this.couponCode,
    this.nextChargeAt,
    this.nextChargeAmount,
    this.scheduledChange,
    this.defaultMethod,
    this.backupMethod,
    this.currentPeriodEnd,
    this.cancelAtPeriodEnd = false,
  });

  final String id;

  /// `Trialing`, `Active`, `PastDue`, `Suspended` or `Canceled`.
  final String state;
  final String productName;
  final String currency;
  final int? unitAmount;

  /// `Monthly` or `Yearly`.
  final String? interval;
  final bool perSeat;
  final int quantity;
  final String? couponCode;
  final DateTime? nextChargeAt;
  final int? nextChargeAmount;
  final ScheduledChange? scheduledChange;
  final CustomerMethod? defaultMethod;
  final CustomerMethod? backupMethod;
  final DateTime? currentPeriodEnd;

  /// UC-29: canceled when [currentPeriodEnd] comes, until then undoable.
  final bool cancelAtPeriodEnd;
}

/// UC-34: a refund of one of the customer's payments.
class CustomerRefund {
  const CustomerRefund({
    required this.amount,
    required this.state,
    required this.createdAt,
  });

  /// In the bill's currency's minor units.
  final int amount;

  /// `Pending`, `Succeeded` or `Failed`.
  final String state;
  final DateTime createdAt;
}

/// A payment of one of the customer's bills.
class CustomerPayment {
  const CustomerPayment({
    required this.state,
    required this.createdAt,
    required this.method,
    this.id = '',
    this.cardBrand,
    this.cardLast4,
    this.refunds = const [],
    this.refundOption,
  });

  final String id;

  /// `Pending`, `Succeeded` or `Failed`.
  final String state;
  final DateTime createdAt;
  final String method;
  final String? cardBrand;
  final String? cardLast4;

  /// Its refunds, oldest first.
  final List<CustomerRefund> refunds;

  /// UC-33: `Automatic` within 7 days of it, `AskSeller` after or for a manual Pix payment, null when there is
  /// nothing to refund.
  final String? refundOption;
}

/// UC-39 step 2: a bill in the customer area, with its payments.
class CustomerBill {
  const CustomerBill({
    required this.id,
    required this.state,
    required this.currency,
    required this.total,
    required this.dueAt,
    required this.payments,
    this.payable = false,
    this.receiptId,
    this.receiptNumber,
  });

  final String id;

  /// `Open`, `Paid` or `Void`.
  final String state;
  final String currency;
  final int total;
  final DateTime dueAt;
  final List<CustomerPayment> payments;

  /// UC-30: overdue, its subscription past due or suspended; the customer may pay it.
  final bool payable;

  /// UC-36: its receipt, once paid and issued one.
  final String? receiptId;
  final int? receiptNumber;
}

/// UC-36 step 2: a paid bill's receipt, with the data it kept as of payment.
class CustomerReceipt {
  const CustomerReceipt({
    required this.number,
    required this.sellerName,
    required this.customerName,
    required this.currency,
    required this.total,
    required this.paidAt,
    required this.lines,
    this.sellerTaxNumber,
    this.customerTaxNumber,
    this.cardBrand,
    this.cardLast4,
  });

  final int number;
  final String sellerName;
  final String? sellerTaxNumber;
  final String customerName;
  final String? customerTaxNumber;
  final String currency;
  final int total;
  final DateTime paidAt;
  final List<ReceiptLine> lines;
  final String? cardBrand;
  final String? cardLast4;
}

/// One line of a receipt: what was charged, how many, and its amount.
class ReceiptLine {
  const ReceiptLine({
    required this.description,
    required this.quantity,
    required this.amount,
  });

  final String description;
  final int quantity;
  final int amount;
}

/// UC-39 step 3: the customer's billing details.
class CustomerDetails {
  const CustomerDetails({
    required this.billingCountry,
    this.name,
    this.email,
    this.taxNumber,
  });

  final String? name;
  final String? email;
  final String billingCountry;
  final String? taxNumber;
}

/// What saving the details came to.
sealed class DetailsSaving {
  const DetailsSaving();
}

/// The details were saved as [details].
final class DetailsSaved extends DetailsSaving {
  const DetailsSaved(this.details);

  final CustomerDetails details;
}

/// The fields the API may refuse (AF-02).
enum DetailsProblem { name, country, taxNumberInvalid, taxNumberMissing }

/// AF-02: the API refused [problem]'s field.
final class DetailsRefused extends DetailsSaving {
  const DetailsRefused(this.problem);

  final DetailsProblem problem;
}

/// The API could not be reached, or answered otherwise.
final class DetailsUnavailable extends DetailsSaving {
  const DetailsUnavailable();
}
