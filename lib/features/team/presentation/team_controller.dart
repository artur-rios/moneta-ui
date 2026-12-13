import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/session/sellers.dart';
import '../data/api_team_repository.dart';
import '../domain/team.dart';

final teamControllerProvider = AsyncNotifierProvider.autoDispose
    .family<TeamController, Team, String>(TeamController.new);

/// A seller's team: the list, and inviting and revoking (UC-04).
class TeamController extends AsyncNotifier<Team> {
  TeamController(this.sellerId);

  final String sellerId;

  TeamRepository get _repository => ref.read(teamRepositoryProvider);

  @override
  Future<Team> build() => ref.read(teamRepositoryProvider).read(sellerId);

  /// Invites [email] as [role], then reloads the team; the problem, or null when it was sent.
  Future<TeamProblem?> invite(String email, SellerRole role) async {
    final problem = await _repository.invite(sellerId, email, role);
    if (problem == null) {
      await _reload();
    }
    return problem;
  }

  /// Revokes an invitation and reloads the team, whatever the answer; the problem, or null when it was revoked.
  Future<TeamProblem?> revoke(String invitationId) async {
    final problem = await _repository.revoke(sellerId, invitationId);
    await _reload();
    return problem;
  }

  Future<void> _reload() async {
    state = await AsyncValue.guard(() => _repository.read(sellerId));
  }
}
