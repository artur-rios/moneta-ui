import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/countries.dart';
import '../../../shared/dates.dart';
import '../../../shared/session/role_names.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/session/session_controller.dart';
import '../data/api_invitations_repository.dart';
import '../domain/invitation.dart';
import 'invitation_controller.dart';

/// An invitation's link: what it invites to, then, signed in with the address it was sent to, either the seller's
/// name and country and the seller created with the person as its first Owner (UC-02), or the seller joined in the
/// invitation's role (UC-05).
class InvitationScreen extends ConsumerWidget {
  const InvitationScreen({required this.token, super.key});

  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lookup = ref.watch(invitationProvider(token));

    return ResponsivePage(
      children: [
        switch (lookup) {
          AsyncData(value: InvitationFound(:final invitation)) =>
            _OpenInvitation(token: token, invitation: invitation),
          AsyncData(value: InvitationUnusable(:final refusal)) => Text(
            refusalMessage(l10n, refusal),
            key: const Key('invitation-unusable'),
            style: text.titleMedium,
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  /// What the page says for an invitation it cannot use (AF-01, AF-02).
  static String refusalMessage(
    AppLocalizations l10n,
    InvitationRefusal refusal,
  ) => switch (refusal) {
    InvitationRefusal.notFound => l10n.invitationDoesNotExist,
    InvitationRefusal.used => l10n.invitationUsedAskNew,
    InvitationRefusal.revoked => l10n.invitationRevokedAskNew,
    InvitationRefusal.expired => l10n.invitationExpiredAskNew,
    InvitationRefusal.alreadyMember => l10n.invitationAlreadyMember,
    InvitationRefusal.otherAddress ||
    InvitationRefusal.unavailable => l10n.requestUnavailable,
  };
}

class _OpenInvitation extends ConsumerStatefulWidget {
  const _OpenInvitation({required this.token, required this.invitation});

  final String token;
  final Invitation invitation;

  @override
  ConsumerState<_OpenInvitation> createState() => _OpenInvitationState();
}

class _OpenInvitationState extends ConsumerState<_OpenInvitation> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _country;
  bool _busy = false;
  InvitationRefusal? _refusal;
  FieldProblem? _nameProblem;
  FieldProblem? _countryProblem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _accept() async {
    setState(() {
      _nameProblem = null;
      _countryProblem = null;
      _refusal = null;
    });
    final joining = widget.invitation.kind == InvitationKind.member;
    if (!joining && !(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _busy = true);
    final repository = ref.read(invitationsRepositoryProvider);
    final outcome = joining
        ? await repository.join(widget.token)
        : await repository.accept(widget.token, _name.text, _country!);
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case SellerCreated(:final sellerId) || SellerJoined(:final sellerId):
        // UC-02 step 7, UC-05 step 6: the seller joins the person's list, and its area opens as the one they act in.
        ref.invalidate(mySellersProvider);
        await ref.read(actingSellerProvider.notifier).choose(sellerId);
        if (mounted) {
          context.go('/sellers/$sellerId');
        }
      case AcceptanceInvalid(:final name, :final country):
        setState(() {
          _busy = false;
          _nameProblem = name;
          _countryProblem = country;
        });
        _form.currentState?.validate();
      case AcceptanceRefused(:final refusal):
        setState(() {
          _busy = false;
          _refusal = refusal;
        });
    }
  }

  String? _fieldMessage(AppLocalizations l10n, FieldProblem? problem) =>
      switch (problem) {
        FieldProblem.required => l10n.fieldRequired,
        FieldProblem.tooLong => l10n.fieldTooLong,
        FieldProblem.unknown => l10n.countryUnknown,
        null => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final signedIn = ref.watch(sessionProvider) != null;
    final invitation = widget.invitation;
    final from = Uri.encodeQueryComponent('/invitations/${widget.token}');
    final joining = invitation.kind == InvitationKind.member;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          joining
              ? l10n.memberInvitationTitle(
                  invitation.sellerName ?? '',
                  roleName(l10n, invitation.role ?? SellerRole.viewer),
                )
              : l10n.invitationTitle,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.invitationSentTo(
            invitation.email,
            formatDate(invitation.expiresAt, locale.toLanguageTag()),
          ),
          style: text.bodyLarge,
        ),
        const SizedBox(height: 24),
        if (!signedIn) ...[
          // AF-04: sign in, or register through Heimdall first, and come back here.
          Text(l10n.invitationSignInFirst, style: text.bodyMedium),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('invitation-sign-in'),
            onPressed: () => context.go('/sign-in?from=$from'),
            child: Text(l10n.signIn),
          ),
        ] else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!joining) ...[
                    TextFormField(
                      key: const Key('seller-name'),
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: l10n.sellerNameLabel,
                      ),
                      validator: (value) {
                        final name = (value ?? '').trim();
                        if (name.isEmpty) {
                          return l10n.fieldRequired;
                        }
                        if (name.length > 100) {
                          return l10n.fieldTooLong;
                        }
                        return _fieldMessage(l10n, _nameProblem);
                      },
                    ),
                    const SizedBox(height: 16),
                    FormField<String>(
                      validator: (_) => _country == null
                          ? l10n.fieldRequired
                          : _fieldMessage(l10n, _countryProblem),
                      builder: (field) => DropdownMenu<String>(
                        key: const Key('seller-country'),
                        label: Text(l10n.sellerCountryLabel),
                        expandedInsets: EdgeInsets.zero,
                        enableFilter: true,
                        requestFocusOnTap: true,
                        menuHeight: 320,
                        errorText: field.errorText,
                        onSelected: (code) {
                          setState(() => _country = code);
                          field.didChange(code);
                        },
                        dropdownMenuEntries: [
                          for (final country in countriesIn(
                            locale.languageCode,
                          ))
                            DropdownMenuEntry(
                              value: country.code,
                              label: country.name,
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (_refusal case final refusal?) ...[
                    const SizedBox(height: 16),
                    Text(
                      refusal == InvitationRefusal.otherAddress
                          ? l10n.invitationOtherAddress(invitation.email)
                          : InvitationScreen.refusalMessage(l10n, refusal),
                      key: const Key('invitation-refused'),
                      style: text.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    if (refusal == InvitationRefusal.otherAddress)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          key: const Key('invitation-sign-out'),
                          onPressed: () {
                            setState(() => _refusal = null);
                            unawaited(
                              ref.read(sessionProvider.notifier).signOut(),
                            );
                          },
                          child: Text(l10n.signOut),
                        ),
                      ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('accept-invitation'),
                    onPressed: _busy ? null : _accept,
                    child: Text(
                      joining ? l10n.joinSeller : l10n.acceptInvitation,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
