import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_seller_invitations_repository.dart';
import '../domain/seller_invitation.dart';

final sellerInvitationsControllerProvider =
    AsyncNotifierProvider.autoDispose<
      SellerInvitationsController,
      List<SellerInvitation>
    >(SellerInvitationsController.new);

/// Platform → Seller invitations: the list, and sending and revoking (UC-01).
class SellerInvitationsController
    extends AsyncNotifier<List<SellerInvitation>> {
  SellerInvitationsRepository get _repository =>
      ref.read(sellerInvitationsRepositoryProvider);

  @override
  Future<List<SellerInvitation>> build() =>
      ref.read(sellerInvitationsRepositoryProvider).list();

  /// Sends an invitation and reloads the list; the problem, or null when it went.
  Future<InvitationProblem?> invite(String email) async {
    final problem = await _repository.invite(email);
    if (problem == null) {
      await _reload();
    }
    return problem;
  }

  /// Revokes an invitation and reloads the list; the problem, or null when it was revoked.
  Future<InvitationProblem?> revoke(String id) async {
    final problem = await _repository.revoke(id);
    await _reload();
    return problem;
  }

  /// UC-01 AF-04: revokes the address's open invitation, then sends a new one.
  Future<InvitationProblem?> replace(String email) async {
    final address = email.trim().toLowerCase();
    final open = await _repository.list(status: InvitationStatus.open);
    for (final invitation in open.where((x) => x.email == address)) {
      final problem = await _repository.revoke(invitation.id);
      if (problem != null && problem != InvitationProblem.alreadyRevoked) {
        await _reload();
        return problem;
      }
    }
    return invite(email);
  }

  Future<void> _reload() async {
    state = await AsyncValue.guard(_repository.list);
  }
}
