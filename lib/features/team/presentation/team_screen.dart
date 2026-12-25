import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../app/router.dart';
import '../../../shared/dates.dart';
import '../../../shared/session/role_names.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/notice.dart';
import '../data/api_team_repository.dart';
import '../domain/team.dart';
import 'team_controller.dart';

/// A seller's team (UC-04): every member sees the members and the open invitations; an Owner of an active seller
/// invites addresses in a role and revokes open invitations (AF-01, AF-08).
class TeamScreen extends ConsumerWidget {
  const TeamScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage =
        membership != null &&
        membership.role == SellerRole.owner &&
        membership.active;
    final team = ref.watch(teamControllerProvider(sellerId));
    // UC-06 AF-05: someone removed, or who left, reads their sellers again, without this one.
    ref.listen(teamControllerProvider(sellerId), (_, next) {
      if (next case AsyncError(error: NoLongerMember())) {
        ref.invalidate(mySellersProvider);
      }
    });

    return ResponsivePage(
      title: l10n.teamTitle,
      subtitle: membership?.name,
      width: PageWidth.list,
      children: [
        if (membership != null && !membership.active)
          Notice(message: l10n.sellerSuspendedReadOnly),
        if (canManage) ...[
          const SizedBox(height: 16),
          _InviteForm(sellerId: sellerId),
        ],
        const SizedBox(height: 24),
        switch (team) {
          AsyncData(:final value) => _TeamList(
            sellerId: sellerId,
            team: value,
            canManage: canManage,
          ),
          AsyncError(error: NoLongerMember()) => Text(
            l10n.noLongerMember,
            style: text.titleMedium,
          ),
          AsyncError() => Row(
            children: [
              Expanded(child: Text(l10n.listUnavailable)),
              TextButton(
                onPressed: () =>
                    ref.invalidate(teamControllerProvider(sellerId)),
                child: Text(l10n.retry),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
        if (membership != null) ...[
          const SizedBox(height: 32),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              key: const Key('team-leave'),
              onPressed: () => _leave(context, ref, membership.name),
              child: Text(l10n.leaveSeller),
            ),
          ),
        ],
      ],
    );
  }

  /// UC-06 step 4: any member leaves, even a suspended seller; the home page opens without it.
  Future<void> _leave(BuildContext context, WidgetRef ref, String name) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showBifrostDialog<bool>(
      context: context,
      size: BifrostDialogSize.confirmation,
      title: l10n.leaveTitle(name),
      content: (context) => Text(l10n.leaveBody),
      actions: (context) => [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.leave),
        ),
      ],
    );
    if (!(confirmed ?? false) || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final problem = await ref
        .read(teamControllerProvider(sellerId).notifier)
        .leave();
    if (problem != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(teamProblemMessage(l10n, problem))),
      );
      return;
    }
    ref.invalidate(mySellersProvider);
    messenger.showSnackBar(SnackBar(content: Text(l10n.teamLeft(name))));
    if (context.mounted) {
      context.go(homePath);
    }
  }
}

String teamProblemMessage(AppLocalizations l10n, TeamProblem problem) =>
    switch (problem) {
      TeamProblem.invalidEmail => l10n.invitationEmailInvalid,
      TeamProblem.alreadyMember => l10n.teamAlreadyMember,
      TeamProblem.alreadyInvited => l10n.teamAlreadyInvited,
      TeamProblem.roleForbids => l10n.teamRoleForbids,
      TeamProblem.suspended => l10n.sellerSuspendedReadOnly,
      TeamProblem.notFound => l10n.invitationNotFound,
      TeamProblem.alreadyUsed => l10n.invitationAlreadyUsed,
      TeamProblem.alreadyRevoked => l10n.invitationAlreadyRevoked,
      TeamProblem.alreadyExpired => l10n.invitationAlreadyExpired,
      TeamProblem.heimdallUnavailable => l10n.heimdallUnavailable,
      TeamProblem.heimdallRefused => l10n.teamHeimdallRefused,
      TeamProblem.memberNotFound => l10n.memberNotFound,
      TeamProblem.lastOwner => l10n.teamLastOwner,
      TeamProblem.noLongerMember => l10n.noLongerMember,
      TeamProblem.unavailable => l10n.requestUnavailable,
    };

class _InviteForm extends ConsumerStatefulWidget {
  const _InviteForm({required this.sellerId});

  final String sellerId;

  @override
  ConsumerState<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends ConsumerState<_InviteForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  SellerRole _role = SellerRole.viewer;
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    final email = _email.text.trim();
    setState(() => _sending = true);
    final problem = await ref
        .read(teamControllerProvider(widget.sellerId).notifier)
        .invite(email, _role);
    if (!mounted) {
      return;
    }
    setState(() => _sending = false);
    final l10n = AppLocalizations.of(context);
    if (problem == null) {
      _email.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          problem == null
              ? l10n.invitationSent(email)
              : teamProblemMessage(l10n, problem),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: TextFormField(
              key: const Key('team-invite-email'),
              controller: _email,
              decoration: InputDecoration(labelText: l10n.inviteEmailLabel),
              keyboardType: TextInputType.emailAddress,
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            ),
          ),
          DropdownMenu<SellerRole>(
            key: const Key('team-invite-role'),
            label: Text(l10n.teamRoleLabel),
            initialSelection: _role,
            onSelected: (role) {
              if (role != null) {
                setState(() => _role = role);
              }
            },
            dropdownMenuEntries: [
              for (final role in SellerRole.values)
                DropdownMenuEntry(value: role, label: roleName(l10n, role)),
            ],
          ),
          FilledButton(
            key: const Key('team-invite-send'),
            onPressed: _sending ? null : _invite,
            child: Text(l10n.sendInvitation),
          ),
        ],
      ),
    );
  }
}

class _TeamList extends ConsumerWidget {
  const _TeamList({
    required this.sellerId,
    required this.team,
    required this.canManage,
  });

  final String sellerId;
  final Team team;
  final bool canManage;

  /// UC-06 step 2: an Owner picks another role; the seller's memberships are read again, since it may be their own
  /// (AF-06).
  Future<void> _changeRole(
    BuildContext context,
    WidgetRef ref,
    TeamMember member,
  ) async {
    final l10n = AppLocalizations.of(context);
    var chosen = member.role;
    // A short pick-one list with no keyboard, whose title carries a name or an address: a sheet on a phone, whose
    // title wraps.
    final role = await showBifrostDialogRoute<SellerRole>(
      context: context,
      size: BifrostDialogSize.confirmation,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => BifrostDialogLayout(
          size: BifrostDialogSize.confirmation,
          title: l10n.changeRoleTitle(member.name ?? member.email),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final role in SellerRole.values)
                ListTile(
                  key: Key('member-role-${apiRoleName(role)}'),
                  title: Text(roleName(l10n, role)),
                  selected: role == chosen,
                  trailing: role == chosen ? const Icon(Icons.check) : null,
                  onTap: () => setState(() => chosen = role),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(chosen),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (role == null || role == member.role || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final problem = await ref
        .read(teamControllerProvider(sellerId).notifier)
        .changeRole(member.id, role);
    ref.invalidate(mySellersProvider);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          problem == null
              ? l10n.roleChanged
              : teamProblemMessage(l10n, problem),
        ),
      ),
    );
  }

  /// UC-06 step 3: an Owner removes a member, after confirming.
  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    TeamMember member,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showBifrostDialog<bool>(
      context: context,
      size: BifrostDialogSize.confirmation,
      title: l10n.removeMemberTitle,
      content: (context) =>
          Text(l10n.removeMemberBody(member.name ?? member.email)),
      actions: (context) => [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.removeMember),
        ),
      ],
    );
    if (!(confirmed ?? false) || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final problem = await ref
        .read(teamControllerProvider(sellerId).notifier)
        .remove(member.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          problem == null
              ? l10n.memberRemoved
              : teamProblemMessage(l10n, problem),
        ),
      ),
    );
  }

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    PendingInvitation invitation,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showBifrostDialog<bool>(
      context: context,
      size: BifrostDialogSize.confirmation,
      title: l10n.revokeTitle,
      content: (context) => Text(l10n.revokeBody(invitation.email)),
      actions: (context) => [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.revoke),
        ),
      ],
    );
    if (!(confirmed ?? false)) {
      return;
    }
    final problem = await ref
        .read(teamControllerProvider(sellerId).notifier)
        .revoke(invitation.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            problem == null
                ? l10n.invitationRevoked
                : teamProblemMessage(l10n, problem),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.teamMembers, style: text.titleMedium),
        for (final member in team.members)
          ListTile(
            key: Key('team-member-${member.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(member.name ?? member.email),
            subtitle: Text('${member.email} · ${roleName(l10n, member.role)}'),
            trailing: canManage
                ? PopupMenuButton<String>(
                    key: Key('member-actions-${member.id}'),
                    tooltip: l10n.memberActions,
                    onSelected: (action) => action == 'role'
                        ? _changeRole(context, ref, member)
                        : _remove(context, ref, member),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'role',
                        child: Text(l10n.changeRole),
                      ),
                      PopupMenuItem(
                        value: 'remove',
                        child: Text(l10n.removeMember),
                      ),
                    ],
                  )
                : null,
          ),
        const SizedBox(height: 16),
        Text(l10n.teamOpenInvitations, style: text.titleMedium),
        if (team.invitations.isEmpty) Text(l10n.teamNoInvitations),
        for (final invitation in team.invitations)
          ListTile(
            key: Key('team-invitation-${invitation.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(invitation.email),
            subtitle: Text(
              [
                roleName(l10n, invitation.role),
                l10n.expiresOn(formatDate(invitation.expiresAt, locale)),
                if (invitation.alreadyRegistered) l10n.alreadyRegistered,
                if (invitation.emailPending) l10n.emailNotYetSent,
              ].join(' · '),
            ),
            trailing: canManage
                ? TextButton(
                    onPressed: () => _revoke(context, ref, invitation),
                    child: Text(l10n.revoke),
                  )
                : null,
          ),
      ],
    );
  }
}
