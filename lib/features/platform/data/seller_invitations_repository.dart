import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';

/// A seller invitation's state, as of the list's reading.
enum InvitationStatus { open, accepted, revoked, expired }

/// A seller invitation in the platform admin's list (FR-PL-05).
class SellerInvitation {
  const SellerInvitation({
    required this.id,
    required this.email,
    required this.status,
    required this.expiresAt,
    this.alreadyRegistered = false,
    this.emailPending = false,
    this.emailGivenUp = false,
  });

  final String id;
  final String email;
  final InvitationStatus status;
  final DateTime expiresAt;

  /// Heimdall found the address registered: the invitee signs in rather than registers (UC-01 AF-05).
  final bool alreadyRegistered;

  /// Moneta's email waits for Hermes (AF-07).
  final bool emailPending;

  final bool emailGivenUp;
}

/// Why an invitation could not be sent or revoked.
enum InvitationProblem {
  invalidEmail,
  alreadyOpen,
  heimdallUnavailable,
  heimdallRefused,
  notFound,
  alreadyUsed,
  alreadyRevoked,
  alreadyExpired,
  unavailable,
}

final sellerInvitationsRepositoryProvider =
    Provider<SellerInvitationsRepository>(
      (ref) => SellerInvitationsRepository(ref.watch(apiProvider)),
    );

/// `/api/platform/seller-invitations` (UC-01).
class SellerInvitationsRepository {
  SellerInvitationsRepository(this._api);

  /// The API's messages the page tells apart (Moneta's SellerInvitationMessages).
  static const _heimdallRefused =
      "Heimdall refused the invitation: allow Moneta's application to send registration invitations in Heimdall, "
      "and keep Moneta's scope invite-only.";
  static const _alreadyAccepted = 'This invitation was already used.';
  static const _alreadyRevoked = 'This invitation was already revoked.';

  final api.Api _api;

  /// The newest invitations, up to the API's largest page.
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

  /// Sends an invitation; null when it went.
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

  /// Revokes an open invitation; null when it was.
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
