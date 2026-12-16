/// A dispute a payment company reported on one of the seller's payments (UC-35).
class Dispute {
  const Dispute({
    required this.id,
    required this.customerEmail,
    required this.customerName,
    required this.amount,
    required this.currency,
    required this.answerBy,
    required this.state,
    required this.companyUrl,
    required this.openedAt,
  });

  final String id;

  /// Null once the customer's personal data was deleted.
  final String? customerEmail;
  final String? customerName;

  /// In minor units.
  final int amount;
  final String currency;
  final DateTime? answerBy;

  /// `Open`, `Won` or `Lost`.
  final String state;

  /// Where it is answered at the company (FR-RF-13); null when Moneta has no link for the company.
  final String? companyUrl;
  final DateTime openedAt;
}

/// UC-35 step 5: the open disputes first, then the newest; [more] when the list was cut.
class Disputes {
  const Disputes({required this.disputes, required this.more});

  final List<Dispute> disputes;
  final bool more;
}

/// `/api/sellers/{sellerId}/disputes` (UC-35).
abstract interface class DisputesRepository {
  Future<Disputes> list(String sellerId);
}
