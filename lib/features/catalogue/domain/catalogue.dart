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
  });

  final String id;
  final String name;
  final String? description;
  final String kind;
  final DateTime? archivedAt;

  bool get archived => archivedAt != null;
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
}
