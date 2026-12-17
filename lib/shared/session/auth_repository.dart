import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart';

import '../api.dart';
import 'session.dart';

/// Why a sign-in step did not go through.
enum SignInProblem {
  invalidCredentials,
  codeRejected,
  noAccess,
  processingRestricted,
  tooManyAttempts,
  invalidRequest,
  unavailable,
}

/// Where a sign-in step ended.
sealed class SignInOutcome {
  const SignInOutcome();
}

final class SignedIn extends SignInOutcome {
  const SignedIn(this.session);

  final Session session;
}

/// Heimdall asks for a second factor: a code from an app, or one emailed.
final class ChallengeIssued extends SignInOutcome {
  const ChallengeIssued(this.challengeToken, this.methods);

  final String challengeToken;
  final List<String> methods;
}

final class SignInRefused extends SignInOutcome {
  const SignInRefused(this.problem);

  final SignInProblem problem;
}

/// Why an invitee's account was not created (FR-AU-14).
enum AccountProblem {
  /// The address has an account already: sign in instead (UC-02 AF-09).
  alreadyHasAccount,

  /// Heimdall no longer takes the invitation's code (UC-02 AF-11).
  codeNotAccepted,

  /// Heimdall takes no account for the invitation's address.
  addressNotAccepted,

  /// The invitation itself cannot be used: [AccountRefused.refusalStatus] and its errors say why.
  invitationUnusable,
  invalidFields,
  tooManyAttempts,
  unavailable,
}

/// Where creating an invitee's account ended.
sealed class AccountCreation {
  const AccountCreation();
}

/// The account exists and the person is signed in.
final class AccountCreated extends AccountCreation {
  const AccountCreated(this.session);

  final Session session;
}

/// The account exists, but signing in needs a step of the sign-in page: the second factor of [challenge].
final class AccountNeedsSignIn extends AccountCreation {
  const AccountNeedsSignIn(this.challenge);

  final ChallengeIssued challenge;
}

final class AccountRefused extends AccountCreation {
  const AccountRefused(
    this.problem, {
    this.nameErrors = const <String>[],
    this.passwordErrors = const <String>[],
    this.failure,
  });

  final AccountProblem problem;

  /// Heimdall's own messages for the name or the password it refused, shown under each field.
  final List<String> nameErrors;
  final List<String> passwordErrors;

  /// The API's answer, for an invitation it found unusable.
  final ApiFailure? failure;
}

/// Where setting a new password from a reset link ended (FR-AU-16).
enum ResetProblem {
  /// The link is invalid, has expired or was already used (UC-45 AF-02).
  linkUnusable,
  invalidPassword,
  tooManyAttempts,
  unavailable,
}

final class ResetRefused {
  const ResetRefused(this.problem, [this.passwordErrors = const <String>[]]);

  final ResetProblem problem;
  final List<String> passwordErrors;
}

/// Why a password recovery request did not go.
enum RecoveryProblem { invalidEmail, tooManyAttempts, unavailable }

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiProvider)),
);

/// The API's sign-in relay (FR-AU-01): one form for members and the platform admin. It also creates an invitee's
/// account (FR-AU-14) and recovers a password (FR-AU-15, FR-AU-16), all on Moneta's pages.
class AuthRepository {
  AuthRepository(this._api);

  /// The API's message for a sign-in it found no account for.
  static const _noAccess = 'This account has no access to Moneta.';

  /// The API's messages for an account it did not create (Moneta's InvitationAccountMessages).
  static const _alreadyHasAccount =
      'This address already has an account. Sign in instead.';
  static const _codeNotAccepted =
      'This invitation can no longer create an account. Ask for a new one.';
  static const _addressNotAccepted =
      "This invitation's address cannot have an account. Ask for a new invitation.";

  /// Heimdall's messages for a reset link it does not take.
  static const _linkUnusable = <String>{
    'Invalid token.',
    'Token expired.',
    'Token already used.',
    "The reset link's token is required.",
  };

  /// Creates the account of [token]'s invitation, with its address, and signs the person in.
  Future<AccountCreation> createAccount(
    String token,
    String name,
    String password,
  ) async {
    final SignInCommandOutput? data;
    try {
      data = (await _api.invitations.invitationsCreateAccount(
        token: token,
        body: CreateInvitationAccountCommand(
          name: name.trim(),
          password: password,
        ),
      )).data;
    } on Object catch (error) {
      return _accountRefused(ApiFailure.from(error));
    }
    return switch (_signedIn(data)) {
      SignedIn(:final session) => AccountCreated(session),
      final ChallengeIssued challenge => AccountNeedsSignIn(challenge),
      SignInRefused() => const AccountRefused(AccountProblem.unavailable),
    };
  }

  /// Asks for a reset link for [email]; null when the API took the request, whether or not the address has an account.
  Future<RecoveryProblem?> requestPasswordRecovery(String email) async {
    try {
      await _api.auth.authRequestPasswordRecovery(
        body: RequestPasswordRecoveryCommand(email: email.trim()),
      );
      return null;
    } on Object catch (error) {
      return switch (ApiFailure.from(error).status) {
        400 => RecoveryProblem.invalidEmail,
        429 => RecoveryProblem.tooManyAttempts,
        _ => RecoveryProblem.unavailable,
      };
    }
  }

  /// Sets [password] through a reset link's [token]; null when it is set.
  Future<ResetRefused?> resetPassword(String token, String password) async {
    try {
      await _api.auth.authResetPassword(
        body: ResetPasswordCommand(token: token, password: password),
      );
      return null;
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return switch (failure.status) {
        400 when failure.errors.any(_linkUnusable.contains) =>
          const ResetRefused(ResetProblem.linkUnusable),
        400 => ResetRefused(ResetProblem.invalidPassword, failure.errors),
        429 => const ResetRefused(ResetProblem.tooManyAttempts),
        _ => const ResetRefused(ResetProblem.unavailable),
      };
    }
  }

  static AccountRefused _accountRefused(ApiFailure failure) {
    if (failure.has(_alreadyHasAccount)) {
      return const AccountRefused(AccountProblem.alreadyHasAccount);
    }
    if (failure.has(_codeNotAccepted)) {
      return const AccountRefused(AccountProblem.codeNotAccepted);
    }
    if (failure.has(_addressNotAccepted)) {
      return const AccountRefused(AccountProblem.addressNotAccepted);
    }
    return switch (failure.status) {
      400 => AccountRefused(
        AccountProblem.invalidFields,
        nameErrors: [
          for (final error in failure.errors)
            if (!error.startsWith('Password')) error,
        ],
        passwordErrors: [
          for (final error in failure.errors)
            if (error.startsWith('Password')) error,
        ],
      ),
      403 || 404 || 409 => AccountRefused(
        AccountProblem.invitationUnusable,
        failure: failure,
      ),
      429 => const AccountRefused(AccountProblem.tooManyAttempts),
      _ => const AccountRefused(AccountProblem.unavailable),
    };
  }

  final Api _api;

  Future<SignInOutcome> signIn(String email, String password) => _relay(
    () => _api.auth.authSignIn(
      body: SignInCommand(email: email.trim(), password: password),
    ),
    challengeStep: false,
  );

  Future<SignInOutcome> verify(
    String challengeToken, {
    String? code,
    String? recoveryCode,
  }) => _relay(
    () => _api.auth.authVerifyTwoFactor(
      body: VerifyTwoFactorCommand(
        challengeToken: challengeToken,
        code: code,
        recoveryCode: recoveryCode,
      ),
    ),
    challengeStep: true,
  );

  /// Emails the challenge's code again; null when it went.
  Future<SignInProblem?> resendCode(String challengeToken) async {
    try {
      await _api.auth.authResendTwoFactorCode(
        body: ResendTwoFactorCodeCommand(challengeToken: challengeToken),
      );
      return null;
    } on Object catch (error) {
      return _problem(ApiFailure.from(error), challengeStep: true);
    }
  }

  Future<SignInOutcome> _relay(
    Future<SignInCommandOutputDataOutput$Response> Function() call, {
    required bool challengeStep,
  }) async {
    final SignInCommandOutput? data;
    try {
      data = (await call()).data;
    } on Object catch (error) {
      return SignInRefused(
        _problem(ApiFailure.from(error), challengeStep: challengeStep),
      );
    }
    return _signedIn(data);
  }

  static SignInOutcome _signedIn(SignInCommandOutput? data) {
    if (data == null) {
      return const SignInRefused(SignInProblem.unavailable);
    }
    if (data.requiresTwoFactor ?? false) {
      return ChallengeIssued(
        data.challengeToken ?? '',
        data.availableMethods ?? const <String>[],
      );
    }
    final token = data.token;
    final expiresAt = data.expiresAt;
    if (token == null || expiresAt == null) {
      return const SignInRefused(SignInProblem.unavailable);
    }
    return SignedIn(
      Session(
        token: token,
        expiresAt: expiresAt,
        role: data.role == SignedInRole.platformAdmin
            ? SessionRole.platformAdmin
            : SessionRole.member,
      ),
    );
  }

  static SignInProblem _problem(
    ApiFailure failure, {
    required bool challengeStep,
  }) => switch (failure.status) {
    400 => SignInProblem.invalidRequest,
    401 =>
      challengeStep
          ? SignInProblem.codeRejected
          : SignInProblem.invalidCredentials,
    403 =>
      failure.has(_noAccess)
          ? SignInProblem.noAccess
          : SignInProblem.processingRestricted,
    429 => SignInProblem.tooManyAttempts,
    _ => SignInProblem.unavailable,
  };
}
