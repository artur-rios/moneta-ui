import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/disputes.dart';

final disputesRepositoryProvider = Provider<DisputesRepository>(
  (ref) => ApiDisputesRepository(ref.watch(apiProvider)),
);

/// [DisputesRepository] over the generated client.
class ApiDisputesRepository implements DisputesRepository {
  ApiDisputesRepository(this._api);

  final api.Api _api;

  @override
  Future<Disputes> list(String sellerId) async {
    final found = (await _api.sellerDisputes.sellerDisputesList(
      sellerId: sellerId,
    )).data;
    return Disputes(
      disputes: [
        for (final dispute
            in found?.disputes ?? const <api.SellerDisputeView>[])
          Dispute(
            id: dispute.id ?? '',
            customerEmail: dispute.customerEmail,
            customerName: dispute.customerName,
            amount: dispute.amount ?? 0,
            currency: dispute.currency ?? '',
            answerBy: dispute.answerBy,
            state: dispute.state?.toJson() ?? '',
            companyUrl: dispute.companyUrl,
            openedAt: dispute.openedAt ?? DateTime.utc(1970),
          ),
      ],
      more: found?.more ?? false,
    );
  }
}
