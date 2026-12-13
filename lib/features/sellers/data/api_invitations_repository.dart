import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/invitation.dart';

final invitationsRepositoryProvider = Provider<InvitationsRepository>(
  (ref) => ApiInvitationsRepository(ref.watch(apiProvider)),
);

/// [InvitationsRepository] over the generated client.
class ApiInvitationsRepository implements InvitationsRepository {
  ApiInvitationsRepository(this._api);

  /// The API's messages the page tells apart (Moneta's InvitationMessages and SellerInvitationMessages).
  static const _used = 'This invitation was already used.';
  static const _revoked = 'This invitation was already revoked.';
  static const _expired = 'This invitation has already expired.';
  static const _nameRequired = 'Name is required.';
  static const _nameTooLong = 'Name must be at most 100 characters.';
  static const _countryRequired = 'Country is required.';
  static const _countryUnknown = 'Country must be an ISO 3166-1 alpha-2 code.';

  final api.Api _api;

  @override
  Future<InvitationLookup> read(String token) async {
    try {
      final data = (await _api.invitations.invitationsGet(token: token)).data;
      if (data?.email == null || data?.expiresAt == null) {
        return const InvitationUnusable(InvitationRefusal.unavailable);
      }
      return InvitationFound(
        Invitation(email: data!.email!, expiresAt: data.expiresAt!),
      );
    } on Object catch (error) {
      return InvitationUnusable(_refusal(ApiFailure.from(error)));
    }
  }

  @override
  Future<Acceptance> accept(String token, String name, String country) async {
    try {
      final data = (await _api.invitations.invitationsAccept(
        token: token,
        body: api.AcceptSellerInvitationCommand(
          name: name.trim(),
          country: country,
        ),
      )).data;
      return data?.sellerId == null
          ? const AcceptanceRefused(InvitationRefusal.unavailable)
          : SellerCreated(data!.sellerId!);
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      if (failure.status == 400) {
        return AcceptanceInvalid(
          name: failure.has(_nameRequired)
              ? FieldProblem.required
              : failure.has(_nameTooLong)
              ? FieldProblem.tooLong
              : null,
          country: failure.has(_countryRequired)
              ? FieldProblem.required
              : failure.has(_countryUnknown)
              ? FieldProblem.unknown
              : null,
        );
      }
      return AcceptanceRefused(_refusal(failure));
    }
  }

  static InvitationRefusal _refusal(ApiFailure failure) =>
      switch (failure.status) {
        404 => InvitationRefusal.notFound,
        403 => InvitationRefusal.otherAddress,
        409 when failure.has(_used) => InvitationRefusal.used,
        409 when failure.has(_revoked) => InvitationRefusal.revoked,
        409 when failure.has(_expired) => InvitationRefusal.expired,
        _ => InvitationRefusal.unavailable,
      };
}
