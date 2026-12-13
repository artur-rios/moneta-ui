/// A seller's catalogue (UC-16 to UC-18), and the repository the presentation reaches the API through.
library;

/// Something a seller sells: a `Plan` or a `OneOff` product, for good.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.kind,
    required this.archivedAt,
    this.prices = const [],
  });

  final String id;
  final String name;
  final String? description;
  final String kind;
  final DateTime? archivedAt;

  /// Its prices, archived ones included, oldest first (UC-17).
  final List<Price> prices;

  bool get archived => archivedAt != null;

  bool get plan => kind == 'Plan';
}

/// What a price charges, amounts in minor units: for a plan, an `interval` (`Monthly` or `Yearly`), a trial and
/// whether it is per seat; for a one-off product, none of those.
class PriceTerms {
  const PriceTerms({
    required this.amountBrl,
    required this.amountUsd,
    required this.interval,
    required this.trialDays,
    required this.perSeat,
  });

  final int? amountBrl;
  final int? amountUsd;
  final String? interval;
  final int? trialDays;
  final bool perSeat;
}

/// A product's price. Once a checkout used it, its terms never change.
class Price {
  const Price({
    required this.id,
    required this.terms,
    required this.usedAt,
    required this.archivedAt,
  });

  final String id;
  final PriceTerms terms;
  final DateTime? usedAt;
  final DateTime? archivedAt;

  bool get archived => archivedAt != null;
}

/// Saving or archiving a price.
sealed class PriceResult {
  const PriceResult();
}

final class PriceSaved extends PriceResult {
  const PriceSaved();
}

/// The API refused it; [used] when a checkout has used the price, so its terms cannot change (409).
final class PriceRefused extends PriceResult {
  const PriceRefused(this.message, {this.used = false});

  final String message;
  final bool used;
}

final class PriceUnavailable extends PriceResult {
  const PriceUnavailable();
}

/// Saving a product.
sealed class ProductResult {
  const ProductResult();
}

final class ProductSaved extends ProductResult {
  const ProductSaved(this.product);

  final Product product;
}

/// The API refused it; [message] says why, as the API wrote it.
final class ProductRefused extends ProductResult {
  const ProductRefused(this.message);

  final String message;
}

final class ProductUnavailable extends ProductResult {
  const ProductUnavailable();
}

/// `/api/sellers/{sellerId}/products`.
abstract interface class CatalogueRepository {
  Future<List<Product>> products(String sellerId);

  Future<ProductResult> create(
    String sellerId, {
    required String name,
    required String? description,
    required String kind,
  });

  Future<ProductResult> update(
    String sellerId,
    String productId, {
    required String name,
    required String? description,
  });

  Future<ProductResult> archive(String sellerId, String productId);

  Future<PriceResult> createPrice(
    String sellerId,
    String productId,
    PriceTerms terms,
  );

  Future<PriceResult> updatePrice(
    String sellerId,
    String priceId,
    PriceTerms terms,
  );

  Future<PriceResult> archivePrice(String sellerId, String priceId);
}
