import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../../../shared/session/sellers.dart';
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

    return ResponsivePage(
      children: [
        if (membership != null) Text(membership.name, style: text.labelLarge),
        Text(l10n.teamTitle, style: text.headlineMedium),
        const SizedBox(height: 8),
        if (membership != null && !membership.active)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.sellerSuspendedReadOnly),
            ),
          ),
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
      ],
    );
  }
}

/// "Owner", "Admin" or "Viewer" in the app's language.
String roleName(AppLocalizations l10n, SellerRole role) => switch (role) {
  SellerRole.owner => l10n.roleOwner,
  SellerRole.admin => l10n.roleAdmin,
  SellerRole.viewer => l10n.roleViewer,
};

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

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    PendingInvitation invitation,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.revokeTitle),
        content: Text(l10n.revokeBody(invitation.email)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.revoke),
          ),
        ],
      ),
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
