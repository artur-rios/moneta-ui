import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/platform_seller.dart';

final platformSellersRepositoryProvider = Provider<PlatformSellersRepository>(
  (ref) => ApiPlatformSellersRepository(ref.watch(apiProvider)),
);

/// [PlatformSellersRepository] over the generated client.
class ApiPlatformSellersRepository implements PlatformSellersRepository {
  ApiPlatformSellersRepository(this._api);

  /// The API's messages the page tells apart (Moneta's PlatformSellerMessages).
  static const _alreadySuspended = 'This seller is already suspended.';
  static const _alreadyActive = 'This seller is already active.';

  final api.Api _api;

  @override
  Future<List<PlatformSeller>> list() async {
    final page = await _api.platformSellers.platformSellersList(pageSize: 100);
    return [
      for (final item in page.data ?? const <api.PlatformSellerQueryOutput>[])
        if (item.id != null && item.name != null && item.createdAt != null)
          PlatformSeller(
            id: item.id!,
            name: item.name!,
            country: item.country ?? '',
            active: item.state != api.SellerState.suspended,
            createdAt: item.createdAt!,
            members: item.members ?? 0,
          ),
    ];
  }

  @override
  Future<SellerStateProblem?> suspend(String id) =>
      _change(() => _api.platformSellers.platformSellersSuspend(id: id));

  @override
  Future<SellerStateProblem?> reactivate(String id) =>
      _change(() => _api.platformSellers.platformSellersReactivate(id: id));

  Future<SellerStateProblem?> _change(Future<Object?> Function() call) async {
    try {
      await call();
      return null;
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return switch (failure.status) {
        404 => SellerStateProblem.notFound,
        409 when failure.has(_alreadySuspended) =>
          SellerStateProblem.alreadySuspended,
        409 when failure.has(_alreadyActive) =>
          SellerStateProblem.alreadyActive,
        _ => SellerStateProblem.unavailable,
      };
    }
  }
}
