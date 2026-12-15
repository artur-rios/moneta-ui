/// How the charged report groups its figures (FR-RP-01).
enum ReportGrouping { day, month }

/// Days, both included, as the API counts them: UTC.
class ReportPeriod {
  const ReportPeriod(this.from, this.to);

  /// The first day, at midnight UTC.
  final DateTime from;

  /// The last day, at midnight UTC.
  final DateTime to;

  @override
  bool operator ==(Object other) =>
      other is ReportPeriod && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// A day's or month's figures, in minor units.
class ChargedLine {
  const ChargedLine({
    required this.period,
    required this.charged,
    required this.refunded,
    required this.kept,
  });

  /// The day, or the month's first day.
  final DateTime period;
  final int charged;
  final int refunded;
  final int kept;
}

/// A currency's figures over the period.
class ChargedFigures {
  const ChargedFigures({
    required this.currency,
    required this.charged,
    required this.refunded,
    required this.kept,
    required this.lines,
  });

  final String currency;
  final int charged;
  final int refunded;
  final int kept;
  final List<ChargedLine> lines;
}

/// UC-43 step 2: what was charged, refunded and kept.
class ChargedReport {
  const ChargedReport({required this.period, required this.currencies});

  final ReportPeriod period;
  final List<ChargedFigures> currencies;
}

/// A payment that failed.
class FailedPaymentLine {
  const FailedPaymentLine({
    required this.customerId,
    required this.customer,
    required this.currency,
    required this.amount,
    required this.declined,
    required this.createdAt,
  });

  final String customerId;

  /// Their name, or email, or null once erased.
  final String? customer;
  final String currency;
  final int amount;

  /// Whether the card was declined; otherwise the company failed.
  final bool declined;
  final DateTime createdAt;
}

/// A PastDue or Suspended subscription.
class TroubledSubscriptionLine {
  const TroubledSubscriptionLine({
    required this.subscriptionId,
    required this.customerId,
    required this.customer,
    required this.product,
    required this.state,
  });

  final String subscriptionId;
  final String customerId;
  final String? customer;
  final String product;

  /// `PastDue` or `Suspended`.
  final String state;
}

/// UC-43 step 3.
class FailuresReport {
  const FailuresReport({
    required this.failedPayments,
    required this.subscriptions,
  });

  final List<FailedPaymentLine> failedPayments;
  final List<TroubledSubscriptionLine> subscriptions;
}

/// What a currency has due.
class DueFigures {
  const DueFigures({
    required this.currency,
    required this.openBills,
    required this.renewals,
    required this.total,
  });

  final String currency;
  final int openBills;
  final int renewals;
  final int total;
}

/// An open bill, or a renewal, due in the period.
class DueLine {
  const DueLine({
    required this.customerId,
    required this.customer,
    required this.currency,
    required this.amount,
    required this.at,
    this.product,
  });

  final String customerId;
  final String? customer;

  /// A renewal's product; null for a bill.
  final String? product;
  final String currency;
  final int amount;
  final DateTime at;
}

/// UC-43 step 4: what is due in the period.
class DueReport {
  const DueReport({
    required this.period,
    required this.currencies,
    required this.bills,
    required this.renewals,
  });

  final ReportPeriod period;
  final List<DueFigures> currencies;
  final List<DueLine> bills;
  final List<DueLine> renewals;
}

/// The seller area's reports (UC-43). A null period asks for the report's default.
abstract interface class ReportsRepository {
  Future<ChargedReport> charged(
    String sellerId,
    ReportPeriod? period,
    ReportGrouping by,
  );

  Future<FailuresReport> failures(String sellerId, ReportPeriod? period);

  Future<DueReport> due(String sellerId, ReportPeriod? period);
}
