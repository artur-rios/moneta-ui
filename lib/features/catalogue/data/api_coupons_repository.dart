import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/catalogue.dart';

final couponsRepositoryProvider = Provider<CouponsRepository>(
  (ref) => ApiCouponsRepository(ref.watch(apiProvider)),
);

/// [CouponsRepository] over the generated client.
class ApiCouponsRepository implements CouponsRepository {
  ApiCouponsRepository(this._api);

  final api.Api _api;

  @override
  Future<List<Coupon>> coupons(String sellerId) async {
    final data = (await _api.coupons.couponsList(sellerId: sellerId)).data;
    return [
      for (final coupon in data?.coupons ?? <api.CouponView>[])
        Coupon(
          id: coupon.id ?? '',
          code: coupon.code ?? '',
          percentOff: coupon.percentOff,
          amountOff: coupon.amountOff,
          currency: coupon.currency,
          duration: coupon.duration?.toJson() ?? '',
          durationPeriods: coupon.durationPeriods,
          expiresAt: coupon.expiresAt,
          maxUses: coupon.maxUses,
          uses: coupon.uses ?? 0,
          archivedAt: coupon.archivedAt,
          products: coupon.products ?? const [],
        ),
    ];
  }

  @override
  Future<CouponResult> create(String sellerId, CouponDraft draft) => _answer(
    () => _api.coupons.couponsCreate(
      sellerId: sellerId,
      body: api.CreateCouponCommand(
        code: draft.code,
        percentOff: draft.percentOff,
        amountOff: draft.amountOff,
        currency: draft.currency,
        duration: draft.duration,
        durationPeriods: draft.durationPeriods,
        expiresAt: draft.expiresAt,
        maxUses: draft.maxUses,
        products: draft.products,
      ),
    ),
  );

  @override
  Future<CouponResult> archive(String sellerId, String couponId) => _answer(
    () => _api.coupons.couponsArchive(sellerId: sellerId, couponId: couponId),
  );

  Future<CouponResult> _answer(
    Future<api.CouponCommandOutputDataOutput$Response> Function() call,
  ) async {
    try {
      await call();
      return const CouponSaved();
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty
          ? const CouponUnavailable()
          : CouponRefused(failure.errors.join('\n'));
    }
  }
}
