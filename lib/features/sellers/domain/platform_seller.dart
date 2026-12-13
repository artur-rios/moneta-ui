/// Platform → Sellers' models (UC-03), and the repository the presentation reaches the API through.
library;

/// A seller as the platform admin sees it: who it is and its state, nothing inside it (FR-PL-10).
class PlatformSeller {
  const PlatformSeller({
    required this.id,
    required this.name,
    required this.country,
    required this.active,
    required this.createdAt,
    required this.members,
  });

  final String id;
  final String name;
  final String country;
  final bool active;
  final DateTime createdAt;
  final int members;
}

/// Why a suspension or reactivation did not go through.
enum SellerStateProblem {
  notFound,
  alreadySuspended,
  alreadyActive,
  unavailable,
}

/// `/api/platform/sellers` (UC-03).
abstract interface class PlatformSellersRepository {
  /// The sellers by name, up to the API's largest page.
  Future<List<PlatformSeller>> list();

  /// Suspends an active seller; null when it was.
  Future<SellerStateProblem?> suspend(String id);

  /// Reactivates a suspended seller; null when it was.
  Future<SellerStateProblem?> reactivate(String id);
}
