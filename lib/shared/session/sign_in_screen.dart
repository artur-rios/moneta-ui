import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/responsive_page.dart';
import 'auth_repository.dart';
import 'password_screens.dart';
import 'sign_in_controller.dart';

/// What the sign-in page says above its form, as its `notice` query names it: never text taken from the address.
enum SignInNotice {
  /// An invitee's address already has an account (UC-02 AF-09).
  accountExists('account-exists'),

  /// A reset link set a new password (UC-45 step 5).
  passwordSet('password-set'),

  /// An invitee's account was created, and signing in needs one more step (UC-02 AF-15).
  accountCreated('account-created');

  const SignInNotice(this.query);

  final String query;

  static SignInNotice? parse(String? query) =>
      values.where((notice) => notice.query == query).firstOrNull;
}

/// Sign-in through Heimdall (FR-AU-01): an email and a password, then a code when Heimdall asks for a second factor.
/// Members and the platform admin use the same form; once signed in, the router takes each where they belong.
/// [email] fills the address in, for an invitee sent here from their invitation.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({this.email, this.notice, this.challenge, super.key});

  final String? email;
  final SignInNotice? notice;

  /// A challenge another page started, whose code step this page opens at.
  final ChallengeIssued? challenge;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _recovery = false;

  @override
  void initState() {
    super.initState();
    if (widget.challenge case final challenge?) {
      // After the first frame: a provider is not changed while the tree builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.resume(challenge);
        }
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  SignInController get _controller =>
      ref.read(signInControllerProvider.notifier);

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    final state = ref.read(signInControllerProvider);
    if (state.awaitingCode) {
      final value = _code.text.trim();
      await (_recovery
          ? _controller.verify(recoveryCode: value)
          : _controller.verify(code: value));
    } else {
      await _controller.signIn(_email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(signInControllerProvider);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.fieldRequired : null;

    return ResponsivePage(
      children: [
        Text(
          state.awaitingCode ? l10n.twoFactorTitle : l10n.signIn,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          state.awaitingCode ? l10n.twoFactorIntro : l10n.signInIntro,
          style: text.bodyLarge,
        ),
        if (widget.notice case final notice?
            when !state.awaitingCode ||
                notice == SignInNotice.accountCreated) ...[
          const SizedBox(height: 16),
          Text(
            switch (notice) {
              SignInNotice.accountExists => l10n.accountExistsSignIn,
              SignInNotice.passwordSet => l10n.passwordSet,
              SignInNotice.accountCreated => l10n.accountCreatedFinishSignIn,
            },
            key: const Key('sign-in-notice'),
            style: text.bodyMedium,
          ),
        ],
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!state.awaitingCode) ...[
                  TextFormField(
                    key: const Key('sign-in-email'),
                    controller: _email,
                    decoration: InputDecoration(labelText: l10n.emailLabel),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: required,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('sign-in-password'),
                    controller: _password,
                    decoration: InputDecoration(labelText: l10n.passwordLabel),
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    validator: required,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      key: const Key('forgot-password'),
                      onPressed: () => context.go(forgotPasswordPath),
                      child: Text(l10n.forgotPassword),
                    ),
                  ),
                ] else ...[
                  TextFormField(
                    key: const Key('sign-in-code'),
                    controller: _code,
                    decoration: InputDecoration(
                      labelText: _recovery
                          ? l10n.recoveryCodeLabel
                          : l10n.codeLabel,
                    ),
                    autofillHints: const [AutofillHints.oneTimeCode],
                    validator: required,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _recovery = !_recovery;
                        _code.clear();
                      }),
                      child: Text(
                        _recovery ? l10n.useCode : l10n.useRecoveryCode,
                      ),
                    ),
                  ),
                ],
                if (state.problem case final problem?) ...[
                  const SizedBox(height: 16),
                  Text(
                    _message(l10n, problem),
                    key: const Key('sign-in-problem'),
                    style: text.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                if (state.codeResent) ...[
                  const SizedBox(height: 16),
                  Text(l10n.codeResent, style: text.bodyMedium),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('sign-in-submit'),
                  onPressed: state.busy ? null : _submit,
                  child: Text(state.awaitingCode ? l10n.verify : l10n.signIn),
                ),
                if (state.awaitingCode) ...[
                  if (state.canResend)
                    TextButton(
                      onPressed: state.busy ? null : _controller.resendCode,
                      child: Text(l10n.resendCode),
                    ),
                  TextButton(
                    onPressed: () {
                      _code.clear();
                      _recovery = false;
                      _controller.restart();
                    },
                    child: Text(l10n.startOver),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _message(AppLocalizations l10n, SignInProblem problem) =>
      switch (problem) {
        SignInProblem.invalidCredentials => l10n.signInInvalidCredentials,
        SignInProblem.codeRejected => l10n.signInCodeRejected,
        SignInProblem.noAccess => l10n.signInNoAccess,
        SignInProblem.processingRestricted => l10n.signInRestricted,
        SignInProblem.tooManyAttempts => l10n.signInTooMany,
        SignInProblem.invalidRequest => l10n.signInInvalidRequest,
        SignInProblem.unavailable => l10n.signInUnavailable,
      };
}
