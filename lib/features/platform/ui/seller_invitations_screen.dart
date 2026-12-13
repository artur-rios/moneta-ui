import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../app/session/session_controller.dart';
import '../../../shared/dates.dart';
import '../data/seller_invitations_repository.dart';
import '../state/seller_invitations_controller.dart';

/// Platform → Seller invitations (UC-01): the platform admin invites an address to create a seller, sees each
/// invitation's state and whether its email went, and revokes open ones.
class SellerInvitationsScreen extends ConsumerStatefulWidget {
  const SellerInvitationsScreen({super.key});

  @override
  ConsumerState<SellerInvitationsScreen> createState() =>
      _SellerInvitationsScreenState();
}

class _SellerInvitationsScreenState
    extends ConsumerState<SellerInvitationsScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  SellerInvitationsController get _controller =>
      ref.read(sellerInvitationsControllerProvider.notifier);

  Future<void> _invite() async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    final email = _email.text.trim();
    setState(() => _sending = true);
    var problem = await _controller.invite(email);
    if (problem == InvitationProblem.alreadyOpen && mounted) {
      if (await _confirmReplace(email)) {
        problem = await _controller.replace(email);
      } else {
        if (mounted) {
          setState(() => _sending = false);
        }
        return;
      }
    }
    if (!mounted) {
      return;
    }
    setState(() => _sending = false);
    final l10n = AppLocalizations.of(context);
    if (problem == null) {
      _email.clear();
      _show(l10n.invitationSent(email));
    } else {
      _show(_message(l10n, problem));
    }
  }

  Future<bool> _confirmReplace(String email) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.invitationAlreadyOpenTitle),
        content: Text(l10n.invitationAlreadyOpenBody(email)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.revokeAndResend),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _revoke(SellerInvitation invitation) async {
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
    final problem = await _controller.revoke(invitation.id);
    if (mounted) {
      final l10n = AppLocalizations.of(context);
      _show(problem == null ? l10n.invitationRevoked : _message(l10n, problem));
    }
  }

  void _show(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final invitations = ref.watch(sellerInvitationsControllerProvider);

    return ResponsivePage(
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.platformTitle, style: text.labelLarge)),
            TextButton(
              onPressed: () =>
                  unawaited(ref.read(sessionProvider.notifier).signOut()),
              child: Text(l10n.signOut),
            ),
          ],
        ),
        Text(l10n.sellerInvitationsTitle, style: text.headlineMedium),
        const SizedBox(height: 8),
        Text(l10n.sellerInvitationsIntro, style: text.bodyLarge),
        const SizedBox(height: 24),
        Form(
          key: _form,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: TextFormField(
                  key: const Key('invite-email'),
                  controller: _email,
                  decoration: InputDecoration(labelText: l10n.inviteEmailLabel),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                  onFieldSubmitted: (_) => _invite(),
                ),
              ),
              FilledButton(
                key: const Key('invite-send'),
                onPressed: _sending ? null : _invite,
                child: Text(l10n.sendInvitation),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        switch (invitations) {
          AsyncData(:final value) when value.isEmpty => Text(
            l10n.noInvitations,
          ),
          AsyncData(:final value) => Column(
            children: [
              for (final invitation in value)
                _InvitationTile(
                  invitation: invitation,
                  onRevoke: () => _revoke(invitation),
                ),
            ],
          ),
          AsyncError() => Row(
            children: [
              Expanded(child: Text(l10n.listUnavailable)),
              TextButton(
                onPressed: () =>
                    ref.invalidate(sellerInvitationsControllerProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  static String _message(AppLocalizations l10n, InvitationProblem problem) =>
      switch (problem) {
        InvitationProblem.invalidEmail => l10n.invitationEmailInvalid,
        InvitationProblem.alreadyOpen => l10n.invitationAlreadyOpenTitle,
        InvitationProblem.heimdallUnavailable => l10n.heimdallUnavailable,
        InvitationProblem.heimdallRefused => l10n.heimdallRefused,
        InvitationProblem.notFound => l10n.invitationNotFound,
        InvitationProblem.alreadyUsed => l10n.invitationAlreadyUsed,
        InvitationProblem.alreadyRevoked => l10n.invitationAlreadyRevoked,
        InvitationProblem.alreadyExpired => l10n.invitationAlreadyExpired,
        InvitationProblem.unavailable => l10n.requestUnavailable,
      };
}

class _InvitationTile extends StatelessWidget {
  const _InvitationTile({required this.invitation, required this.onRevoke});

  final SellerInvitation invitation;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final details = <String>[
      switch (invitation.status) {
        InvitationStatus.open => l10n.stateOpen,
        InvitationStatus.accepted => l10n.stateAccepted,
        InvitationStatus.revoked => l10n.stateRevoked,
        InvitationStatus.expired => l10n.stateExpired,
      },
      if (invitation.status == InvitationStatus.open)
        l10n.expiresOn(formatDate(invitation.expiresAt, locale)),
      if (invitation.alreadyRegistered) l10n.alreadyRegistered,
      if (invitation.emailPending) l10n.emailNotYetSent,
      if (invitation.emailGivenUp) l10n.emailGivenUp,
    ];
    return ListTile(
      key: Key('invitation-${invitation.id}'),
      contentPadding: EdgeInsets.zero,
      title: Text(invitation.email),
      subtitle: Text(details.join(' · ')),
      trailing: invitation.status == InvitationStatus.open
          ? TextButton(onPressed: onRevoke, child: Text(l10n.revoke))
          : null,
    );
  }
}
