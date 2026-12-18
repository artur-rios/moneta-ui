import '../../../shared/cancellation.dart';
import '../../../shared/plan_change.dart';

/// UC-40 steps 1 and 2: a customer in the seller area's search.
class SellerCustomer {
  const SellerCustomer({
    required this.id,
    required this.billingCountry,
    required this.createdAt,
    this.email,
    this.name,
    this.reference,
    this.deletedAt,
  });

  final String id;

  /// Null once their personal data was deleted (UC-41).
  final String? email;
  final String? name;
  final String billingCountry;

  /// How the seller's app knows them.
  final String? reference;
  final DateTime createdAt;
  final DateTime? deletedAt;
}

/// UC-40 step 3: a customer's page, with their subscriptions and their bills' payments and refunds.
class CustomerPage {
  const CustomerPage({
    required this.customer,
    required this.subscriptions,
    required this.bills,
    this.taxNumber,
  });

  final SellerCustomer customer;
  final String? taxNumber;
  final List<CustomerPageSubscription> subscriptions;
  final List<CustomerPageBill> bills;
}

/// A subscription on a customer's page, whose plan, seats or coupon an Owner or Admin may change (UC-28), and which
/// they may cancel, or whose cancellation they may undo (UC-29).
class CustomerPageSubscription {
  const CustomerPageSubscription({
    required this.id,
    required this.productName,
    required this.state,
    this.priceId = '',
    this.currency = 'BRL',
    this.unitAmount,
    this.interval,
    this.perSeat = false,
    this.quantity = 1,
    this.couponCode,
    this.scheduledChange,
    this.currentPeriodEnd,
    this.cancelAtPeriodEnd = false,
  });

  /// Its public identifier, which support and the App API name it by.
  final String id;
  final String productName;

  /// As the API spells it: `Trialing`, `Active`, `PastDue`, `Suspended` or `Canceled`.
  final String state;

  /// Its price's public identifier.
  final String priceId;

  /// `BRL` or `USD`, for good: a change keeps it.
  final String currency;

  /// Its price's amount per period, in minor units of [currency].
  final int? unitAmount;

  /// `Monthly` or `Yearly`.
  final String? interval;
  final bool perSeat;
  final int quantity;
  final String? couponCode;

  /// The price or seats it takes at its next renewal (UC-28 step 5).
  final ScheduledChange? scheduledChange;

  /// When its current period ends: it renews then, or ends when [cancelAtPeriodEnd].
  final DateTime? currentPeriodEnd;

  /// UC-29 step 2: canceled when [currentPeriodEnd] comes, until then undoable.
  final bool cancelAtPeriodEnd;

  /// Whether it can still be canceled: anything but Canceled (AF-01).
  bool get cancelable => state != 'Canceled';

  /// Whether a cancellation at the end of the period waits, which can be undone (step 5).
  bool get cancellationPending => cancelable && cancelAtPeriodEnd;

  /// Whether its price, seats or coupon can be changed: Trialing, Active or PastDue (UC-28 AF-10).
  bool get changeable => switch (state) {
    'Trialing' || 'Active' || 'PastDue' => true,
    _ => false,
  };
}

/// A bill on a customer's page.
class CustomerPageBill {
  const CustomerPageBill({
    required this.id,
    required this.state,
    required this.currency,
    required this.total,
    required this.dueAt,
    required this.payments,
  });

  final String id;

  /// `Open`, `Paid` or `Void`.
  final String state;
  final String currency;
  final int total;
  final DateTime dueAt;
  final List<CustomerPagePayment> payments;
}

/// A payment on a customer's page, which an Owner or Admin may refund (UC-34).
class CustomerPagePayment {
  const CustomerPagePayment({
    required this.id,
    required this.state,
    required this.amount,
    required this.createdAt,
    required this.refunds,
    this.cardBrand,
    this.cardLast4,
  });

  final String id;

  /// `Pending`, `Succeeded` or `Failed`.
  final String state;
  final int amount;
  final DateTime createdAt;
  final String? cardBrand;
  final String? cardLast4;
  final List<CustomerPageRefund> refunds;

  /// What is left to refund: its amount less every refund that did not fail.
  int get refundable => state == 'Succeeded'
      ? amount -
            refunds
                .where((refund) => refund.state != 'Failed')
                .fold(0, (sum, refund) => sum + refund.amount)
      : 0;

  /// Whether a refund of it is being confirmed: only one is asked at a time.
  bool get refundPending => refunds.any((refund) => refund.state == 'Pending');
}

/// A refund of a payment on a customer's page.
class CustomerPageRefund {
  const CustomerPageRefund({
    required this.amount,
    required this.state,
    required this.createdAt,
  });

  final int amount;

  /// `Pending`, `Succeeded` or `Failed`.
  final String state;
  final DateTime createdAt;
}

/// How a refund asked from the seller area went (UC-34).
sealed class RefundOutcome {
  const RefundOutcome();
}

/// The company returned the money (201).
class RefundDone extends RefundOutcome {
  const RefundDone();
}

/// The company is confirming it (202); its events settle it.
class RefundProcessing extends RefundOutcome {
  const RefundProcessing();
}

/// The API refused it, with its reason (400, 403, 404, 409, 422).
class RefundRefused extends RefundOutcome {
  const RefundRefused(this.message);

  final String message;
}

/// The API or the company could not be reached (503, or no answer); nothing was refunded.
class RefundUnavailable extends RefundOutcome {
  const RefundUnavailable();
}

/// The seller area's calls about customers (UC-40), their refunds (UC-34), and the change (UC-28) and cancellation
/// (UC-29) of their subscriptions.
abstract interface class CustomersRepository {
  /// The seller's customers whose email, name or reference contains [search], or the newest without one.
  Future<List<SellerCustomer>> search(String sellerId, {String? search});

  /// A customer's page.
  Future<CustomerPage> customer(String sellerId, String customerId);

  /// Everything kept about the customer, as the JSON text of one file (FR-CU-05); null when refused or unreachable.
  Future<String?> export(String sellerId, String customerId);

  /// Refunds [amount] of the payment, or whatever remains when null (UC-34).
  Future<RefundOutcome> refund(
    String sellerId,
    String paymentId, {
    int? amount,
  });

  /// Deletes the customer's personal data, on their request (UC-41): null once done, else why not ('' when unreachable).
  Future<String?> erase(String sellerId, String customerId);

  /// UC-28 step 1 (FR-SB-24): the seller's plan prices a subscription in [currency] may move to, not archived, of
  /// products not archived, oldest first; [currentPriceId] is marked as the subscription's own.
  Future<List<PriceOption>> changePrices(
    String sellerId, {
    required String currency,
    required String currentPriceId,
  });

  /// UC-28: moves the subscription to [priceId] with [quantity] seats, sets the coupon [couponCode] or removes it, or
  /// several at once; what is left out stays as it is.
  Future<PlanChangeOutcome> changeSubscription(
    String sellerId,
    String subscriptionId, {
    String? priceId,
    int? quantity,
    String? couponCode,
    bool removeCoupon = false,
  });

  /// Cancels the subscription [subscriptionId] now, or at the end of its period (UC-29 steps 1 to 3).
  Future<CancellationOutcome> cancelSubscription(
    String sellerId,
    String subscriptionId, {
    required bool immediately,
  });

  /// Undoes a cancellation at the end of the period (UC-29 step 5).
  Future<CancellationOutcome> undoCancellation(
    String sellerId,
    String subscriptionId,
  );
}
