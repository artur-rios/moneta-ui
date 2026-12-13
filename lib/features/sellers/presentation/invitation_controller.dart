import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_invitations_repository.dart';
import '../domain/invitation.dart';

/// The invitation a link holds (UC-02 step 1).
final invitationProvider = FutureProvider.autoDispose
    .family<InvitationLookup, String>(
      (ref, token) => ref.watch(invitationsRepositoryProvider).read(token),
    );
