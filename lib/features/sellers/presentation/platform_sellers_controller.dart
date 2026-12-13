import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_platform_sellers_repository.dart';
import '../domain/platform_seller.dart';

final platformSellersControllerProvider =
    AsyncNotifierProvider.autoDispose<
      PlatformSellersController,
      List<PlatformSeller>
    >(PlatformSellersController.new);

/// Platform → Sellers: the list, and suspending and reactivating (UC-03).
class PlatformSellersController extends AsyncNotifier<List<PlatformSeller>> {
  PlatformSellersRepository get _repository =>
      ref.read(platformSellersRepositoryProvider);

  @override
  Future<List<PlatformSeller>> build() =>
      ref.read(platformSellersRepositoryProvider).list();

  /// Suspends or reactivates the seller, then reloads the list whatever the answer, since a refusal means the list
  /// was out of date (AF-03); the problem, or null when it went.
  Future<SellerStateProblem?> setActive(
    String id, {
    required bool active,
  }) async {
    final problem = active
        ? await _repository.reactivate(id)
        : await _repository.suspend(id);
    state = await AsyncValue.guard(_repository.list);
    return problem;
  }
}
