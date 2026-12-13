import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/catalogue.dart';

final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => ApiCatalogueRepository(ref.watch(apiProvider)),
);

/// [CatalogueRepository] over the generated client.
class ApiCatalogueRepository implements CatalogueRepository {
  ApiCatalogueRepository(this._api);

  final api.Api _api;

  @override
  Future<List<Product>> products(String sellerId) async {
    final data = (await _api.products.productsList(sellerId: sellerId)).data;
    return [
      for (final product in data?.products ?? <api.ProductView>[])
        _product(
          product.id,
          product.name,
          product.description,
          product.kind,
          product.archivedAt,
        ),
    ];
  }

  @override
  Future<ProductResult> create(
    String sellerId, {
    required String name,
    required String? description,
    required String kind,
  }) => _answer(
    () => _api.products.productsCreate(
      sellerId: sellerId,
      body: api.CreateProductCommand(
        name: name,
        description: description,
        kind: kind,
      ),
    ),
  );

  @override
  Future<ProductResult> update(
    String sellerId,
    String productId, {
    required String name,
    required String? description,
  }) => _answer(
    () => _api.products.productsUpdate(
      sellerId: sellerId,
      productId: productId,
      body: api.UpdateProductCommand(name: name, description: description),
    ),
  );

  @override
  Future<ProductResult> archive(String sellerId, String productId) => _answer(
    () =>
        _api.products.productsArchive(sellerId: sellerId, productId: productId),
  );

  Future<ProductResult> _answer(
    Future<api.ProductCommandOutputDataOutput$Response> Function() call,
  ) async {
    try {
      final data = (await call()).data;
      return data == null
          ? const ProductUnavailable()
          : ProductSaved(
              _product(
                data.id,
                data.name,
                data.description,
                data.kind,
                data.archivedAt,
              ),
            );
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty
          ? const ProductUnavailable()
          : ProductRefused(failure.errors.join('\n'));
    }
  }

  static Product _product(
    String? id,
    String? name,
    String? description,
    api.ProductKind? kind,
    DateTime? archivedAt,
  ) => Product(
    id: id ?? '',
    name: name ?? '',
    description: description,
    kind: kind?.toJson() ?? '',
    archivedAt: archivedAt,
  );
}
