import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/seller_invitation.dart';

final sellerInvitationsRepositoryProvider =
    Provider<SellerInvitationsRepository>(
      (ref) => ApiSellerInvitationsRepository(ref.watch(apiProvider)),
    );

/// [SellerInvitationsRepository] over the generated client.
class ApiSellerInvitationsRepository implements SellerInvitationsRepository {
  ApiSellerInvitationsRepository(this._api);

  /// The API's messages the page tells apart (Moneta's SellerInvitationMessages).
  static const _heimdallRefused =
      "Heimdall refused the invitation: allow Moneta's application to send registration invitations in Heimdall, "
      "and keep Moneta's scope invite-only.";
  static const _alreadyAccepted = 'This invitation was already used.';
  static const _alreadyRevoked = 'This invitation was already revoked.';

  final api.Api _api;

  @override
  Future<List<SellerInvitation>> list({InvitationStatus? status}) async {
    final page = await _api.platformSellerInvitations
        .platformSellerInvitationsList(
          state: status == null ? null : _stateName(status),
          pageSize: 100,
        );
    return [
      for (final item in page.data ?? const <api.SellerInvitationQueryOutput>[])
        if (item.id != null && item.email != null && item.expiresAt != null)
          SellerInvitation(
            id: item.id!,
            email: item.email!,
            status: _status(item.state),
            expiresAt: item.expiresAt!,
            alreadyRegistered:
                item.heimdallResult ==
                api.HeimdallInvitationResult.alreadyRegistered,
            emailPending: item.emailState == api.OutgoingEmailState.pending,
            emailGivenUp: item.emailState == api.OutgoingEmailState.givenUp,
          ),
    ];
  }

  @override
  Future<InvitationProblem?> invite(String email) async {
    try {
      await _api.platformSellerInvitations.platformSellerInvitationsInvite(
        body: api.InviteSellerCommand(email: email.trim()),
      );
      return null;
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return switch (failure.status) {
        400 => InvitationProblem.invalidEmail,
        409 => InvitationProblem.alreadyOpen,
        503 =>
          failure.has(_heimdallRefused)
              ? InvitationProblem.heimdallRefused
              : InvitationProblem.heimdallUnavailable,
        _ => InvitationProblem.unavailable,
      };
    }
  }

  @override
  Future<InvitationProblem?> revoke(String id) async {
    try {
      await _api.platformSellerInvitations.platformSellerInvitationsRevoke(
        id: id,
      );
      return null;
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return switch (failure.status) {
        404 => InvitationProblem.notFound,
        409 when failure.has(_alreadyAccepted) => InvitationProblem.alreadyUsed,
        409 when failure.has(_alreadyRevoked) =>
          InvitationProblem.alreadyRevoked,
        409 => InvitationProblem.alreadyExpired,
        _ => InvitationProblem.unavailable,
      };
    }
  }

  static String _stateName(InvitationStatus status) => switch (status) {
    InvitationStatus.open => 'Open',
    InvitationStatus.accepted => 'Accepted',
    InvitationStatus.revoked => 'Revoked',
    InvitationStatus.expired => 'Expired',
  };

  static InvitationStatus _status(api.InvitationState? state) =>
      switch (state) {
        api.InvitationState.accepted => InvitationStatus.accepted,
        api.InvitationState.revoked => InvitationStatus.revoked,
        api.InvitationState.expired => InvitationStatus.expired,
        _ => InvitationStatus.open,
      };
}
