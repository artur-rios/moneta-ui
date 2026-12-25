import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/countries.dart';
import '../../../shared/dates.dart';
import '../../../shared/session/account_field_messages.dart';
import '../../../shared/session/auth_repository.dart';
import '../../../shared/session/role_names.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/session/session_controller.dart';
import '../data/api_invitations_repository.dart';
import '../domain/invitation.dart';
import 'invitation_controller.dart';

/// An invitation's link: what it invites to; signed out, the form that creates the invitee's account (FR-AU-14) or the
/// way to sign in; then, signed in with the address it was sent to, either the seller's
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
      kind: PageKind.focused,
      width: PageWidth.form,
      title: switch (lookup) {
        AsyncData(value: InvitationFound(:final invitation)) =>
          invitationHeading(l10n, invitation),
        _ => null,
      },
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

  /// The page's title for an invitation it can use: the seller and the role it joins, or creating a seller.
  static String invitationHeading(
    AppLocalizations l10n,
    Invitation invitation,
  ) => invitation.kind == InvitationKind.member
      ? l10n.memberInvitationTitle(
          invitation.sellerName ?? '',
          roleName(l10n, invitation.role ?? SellerRole.viewer),
        )
      : l10n.invitationTitle;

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
    final joining = invitation.kind == InvitationKind.member;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          l10n.invitationSentTo(
            invitation.email,
            formatDate(invitation.expiresAt, locale.toLanguageTag()),
          ),
          style: text.bodyLarge,
        ),
        const SizedBox(height: 24),
        if (!signedIn)
          // AF-04: create the account here, or sign in, and accept next.
          _AccountForm(token: widget.token, email: invitation.email)
        else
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

/// The sign-in page for [email], returning to [token]'s invitation, with [notice] above its form.
String _signInFor(String token, String email, {String? notice}) => Uri(
  path: '/sign-in',
  queryParameters: {
    'from': '/invitations/$token',
    'email': email,
    'notice': ?notice,
  },
).toString();

/// An invitee's account, created on Moneta's page with the invitation's address (FR-AU-14, UC-02 step 3).
class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({required this.token, required this.email});

  final String token;
  final String email;

  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  AccountRefused? _refused;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _refused = null);
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _busy = true);
    final outcome = await ref
        .read(authRepositoryProvider)
        .createAccount(widget.token, _name.text, _password.text);
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case AccountCreated(:final session):
        // The page turns to the acceptance step once the session starts.
        await ref.read(sessionProvider.notifier).grant(session);
      case AccountNeedsSignIn(:final challenge):
        // UC-02 AF-15: the account exists and Heimdall asks for a second factor; the sign-in page takes the
        // challenge (a reload loses it, and the person signs in with the password they just chose).
        context.go(
          _signInFor(widget.token, widget.email, notice: 'account-created'),
          extra: challenge,
        );
      case AccountRefused(problem: AccountProblem.alreadyHasAccount):
        // AF-09: the address has an account; sign in with it instead.
        context.go(
          _signInFor(widget.token, widget.email, notice: 'account-exists'),
        );
      case final AccountRefused refused:
        setState(() {
          _busy = false;
          _refused = refused;
        });
        _form.currentState?.validate();
    }
  }

  String? _problem(AppLocalizations l10n) => switch (_refused) {
    null => null,
    AccountRefused(problem: AccountProblem.codeNotAccepted) =>
      l10n.invitationCannotCreateAccount,
    AccountRefused(problem: AccountProblem.addressNotAccepted) =>
      l10n.invitationAddressNotAccepted,
    AccountRefused(
      problem: AccountProblem.invitationUnusable,
      :final failure?,
    ) =>
      InvitationScreen.refusalMessage(
        l10n,
        ApiInvitationsRepository.refusalOf(failure),
      ),
    AccountRefused(problem: AccountProblem.tooManyAttempts) =>
      l10n.tooManyAttempts,
    AccountRefused(problem: AccountProblem.invalidFields) => null,
    _ => l10n.requestUnavailable,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final problem = _problem(l10n);
    String? fieldErrors(List<String>? errors) =>
        localizedFieldMessages(l10n, errors);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.createAccountTitle, style: text.titleLarge),
            const SizedBox(height: 8),
            Text(l10n.invitationSignInFirst, style: text.bodyMedium),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('account-email'),
              controller: _email,
              readOnly: true,
              decoration: InputDecoration(labelText: l10n.emailLabel),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('account-name'),
              controller: _name,
              decoration: InputDecoration(labelText: l10n.nameLabel),
              autofillHints: const [AutofillHints.name],
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.fieldRequired
                  : fieldErrors(_refused?.nameErrors),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('account-password'),
              controller: _password,
              decoration: InputDecoration(labelText: l10n.passwordLabel),
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) => (value ?? '').isEmpty
                  ? l10n.fieldRequired
                  : fieldErrors(_refused?.passwordErrors),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('account-confirm'),
              controller: _confirm,
              decoration: InputDecoration(labelText: l10n.confirmPasswordLabel),
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) =>
                  value != _password.text ? l10n.passwordsDoNotMatch : null,
              onFieldSubmitted: (_) => _busy ? null : _create(),
            ),
            if (problem != null) ...[
              const SizedBox(height: 16),
              Text(
                problem,
                key: const Key('account-problem'),
                style: text.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('create-account'),
              onPressed: _busy ? null : _create,
              child: Text(l10n.createAccount),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('already-have-account'),
              onPressed: () =>
                  context.go(_signInFor(widget.token, widget.email)),
              child: Text(l10n.alreadyHaveAccount),
            ),
          ],
        ),
      ),
    );
  }
}
