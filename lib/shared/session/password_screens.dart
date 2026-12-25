import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/responsive_page.dart';
import 'account_field_messages.dart';
import 'auth_repository.dart';
import 'sign_in_screen.dart';

/// Password recovery's page (UC-45 step 1, FR-AU-15).
const forgotPasswordPath = '/forgot-password';

/// The page a reset link opens, with its token in `?token=` (UC-45 step 4, FR-AU-16).
const resetPasswordPath = '/reset-password';

/// Asks for a reset link: whatever the address, the page says the same once the API took the request (FR-AU-15).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  RecoveryProblem? _problem;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _problem = null);
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _busy = true);
    final problem = await ref
        .read(authRepositoryProvider)
        .requestPasswordRecovery(_email.text);
    if (mounted) {
      setState(() {
        _busy = false;
        _problem = problem;
        _sent = problem == null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final problem = switch (_problem) {
      RecoveryProblem.invalidEmail => l10n.invitationEmailInvalid,
      RecoveryProblem.tooManyAttempts => l10n.tooManyAttempts,
      RecoveryProblem.unavailable => l10n.requestUnavailable,
      null => null,
    };

    return ResponsivePage(
      kind: PageKind.focused,
      width: PageWidth.form,
      title: l10n.forgotPasswordTitle,
      children: [
        const SizedBox(height: 8),
        Text(
          _sent ? l10n.resetLinkSent : l10n.forgotPasswordIntro,
          key: _sent ? const Key('reset-link-sent') : null,
          style: text.bodyLarge,
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_sent) ...[
                  TextFormField(
                    key: const Key('recovery-email'),
                    controller: _email,
                    decoration: InputDecoration(labelText: l10n.emailLabel),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? l10n.fieldRequired
                        : null,
                    onFieldSubmitted: (_) => _busy ? null : _send(),
                  ),
                  if (problem != null) ...[
                    const SizedBox(height: 16),
                    _Problem(problem),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('send-reset-link'),
                    onPressed: _busy ? null : _send,
                    child: Text(l10n.sendResetLink),
                  ),
                ],
                TextButton(
                  onPressed: () => context.go('/sign-in'),
                  child: Text(l10n.signIn),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Sets a new password with a reset link's [token] (FR-AU-16), then sends the person to sign in with it.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({required this.token, super.key});

  /// The link's token; null or empty when the link lost it (copied in part).
  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  ResetRefused? _refused;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _set() async {
    setState(() => _refused = null);
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _busy = true);
    final refused = await ref
        .read(authRepositoryProvider)
        .resetPassword(widget.token!, _password.text);
    if (!mounted) {
      return;
    }
    if (refused == null) {
      context.go(
        Uri(
          path: '/sign-in',
          queryParameters: {'notice': SignInNotice.passwordSet.query},
        ).toString(),
      );
      return;
    }
    setState(() {
      _busy = false;
      _refused = refused;
    });
    _form.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final token = widget.token ?? '';
    final unusable = token.isEmpty
        ? l10n.resetLinkIncomplete
        : _refused?.problem == ResetProblem.linkUnusable
        ? l10n.resetLinkUnusable
        : null;
    final problem = switch (_refused?.problem) {
      ResetProblem.tooManyAttempts => l10n.tooManyAttempts,
      ResetProblem.unavailable => l10n.requestUnavailable,
      _ => null,
    };

    return ResponsivePage(
      kind: PageKind.focused,
      width: PageWidth.form,
      title: l10n.resetPasswordTitle,
      children: [
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: unusable != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unusable,
                      key: const Key('reset-link-unusable'),
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('ask-new-reset-link'),
                      onPressed: () => context.go(forgotPasswordPath),
                      child: Text(l10n.askNewResetLink),
                    ),
                  ],
                )
              : Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('reset-password'),
                        controller: _password,
                        decoration: InputDecoration(
                          labelText: l10n.newPasswordLabel,
                        ),
                        obscureText: true,
                        autofillHints: const [AutofillHints.newPassword],
                        // Read at validation, after a refusal set [_refused] and before the page rebuilt.
                        validator: (value) => (value ?? '').isEmpty
                            ? l10n.fieldRequired
                            : localizedFieldMessages(
                                l10n,
                                _refused?.passwordErrors,
                              ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const Key('reset-confirm'),
                        controller: _confirm,
                        decoration: InputDecoration(
                          labelText: l10n.confirmPasswordLabel,
                        ),
                        obscureText: true,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (value) => value != _password.text
                            ? l10n.passwordsDoNotMatch
                            : null,
                        onFieldSubmitted: (_) => _busy ? null : _set(),
                      ),
                      if (problem != null) ...[
                        const SizedBox(height: 16),
                        _Problem(problem),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('set-password'),
                        onPressed: _busy ? null : _set,
                        child: Text(l10n.setPassword),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.error),
  );
}
