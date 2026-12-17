import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../../shared/session/sellers.dart';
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
  static const _alreadyMember = 'You are already a member of this seller.';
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
      final member = data!.kind == api.InvitationKind.member;
      return InvitationFound(
        Invitation(
          email: data.email!,
          expiresAt: data.expiresAt!,
          kind: member ? InvitationKind.member : InvitationKind.seller,
          sellerName: data.sellerName,
          role: switch (data.role) {
            api.MemberRole.owner => SellerRole.owner,
            api.MemberRole.admin => SellerRole.admin,
            api.MemberRole.viewer => SellerRole.viewer,
            _ => null,
          },
        ),
      );
    } on Object catch (error) {
      return InvitationUnusable(refusalOf(ApiFailure.from(error)));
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
      return AcceptanceRefused(refusalOf(failure));
    }
  }

  @override
  Future<Acceptance> join(String token) async {
    try {
      final data = (await _api.invitations.invitationsAccept(
        token: token,
        body: const api.AcceptSellerInvitationCommand(),
      )).data;
      return data?.sellerId == null
          ? const AcceptanceRefused(InvitationRefusal.unavailable)
          : SellerJoined(data!.sellerId!);
    } on Object catch (error) {
      return AcceptanceRefused(refusalOf(ApiFailure.from(error)));
    }
  }

  /// What the page says for an API refusal of an invitation [failure] carries; the account form reuses it.
  static InvitationRefusal refusalOf(ApiFailure failure) =>
      switch (failure.status) {
        404 => InvitationRefusal.notFound,
        403 => InvitationRefusal.otherAddress,
        409 when failure.has(_used) => InvitationRefusal.used,
        409 when failure.has(_revoked) => InvitationRefusal.revoked,
        409 when failure.has(_expired) => InvitationRefusal.expired,
        409 when failure.has(_alreadyMember) => InvitationRefusal.alreadyMember,
        _ => InvitationRefusal.unavailable,
      };
}
