import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../../shared/session/customer_session.dart';
import '../domain/session_opening.dart';

final customerAreaRepositoryProvider = Provider<CustomerAreaRepository>(
  (ref) => ApiCustomerAreaRepository(ref.watch(apiProvider)),
);

/// [CustomerAreaRepository] over the generated client.
class ApiCustomerAreaRepository implements CustomerAreaRepository {
  ApiCustomerAreaRepository(this._api);

  final api.Api _api;

  @override
  Future<SessionOpening> openSession(String token) async {
    try {
      final data = (await _api.customerArea.customerAreaOpenSession(
        body: api.OpenCustomerSessionCommand(token: token),
      )).data;
      if (data?.token == null ||
          data?.customerId == null ||
          data?.sellerId == null ||
          data?.sellerName == null) {
        return const OpeningUnavailable();
      }
      return SessionOpened(
        CustomerSession(
          token: data!.token!,
          customerId: data.customerId!,
          customerName: data.customerName,
          customerEmail: data.customerEmail,
          sellerId: data.sellerId!,
          sellerName: data.sellerName!,
          returnUrl: data.returnUrl,
        ),
      );
    } on Object catch (error) {
      return ApiFailure.from(error).status == 410
          ? const LinkRefused()
          : const OpeningUnavailable();
    }
  }

  @override
  Future<LinkRequestOutcome> requestLink(String sellerId, String email) async {
    try {
      await _api.customerArea.customerAreaRequestLink(
        sellerId: sellerId,
        body: api.RequestSessionLinkCommand(email: email),
      );
      return LinkRequestOutcome.sent;
    } on Object catch (error) {
      return switch (ApiFailure.from(error).status) {
        400 => LinkRequestOutcome.invalidEmail,
        429 => LinkRequestOutcome.tooMany,
        _ => LinkRequestOutcome.unavailable,
      };
    }
  }
}
