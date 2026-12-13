import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart';

import '../../../app/session/session.dart';
import '../../../shared/api.dart';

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

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiProvider)),
);

/// The API's sign-in relay (FR-AU-01): one form for members and the platform admin.
class AuthRepository {
  AuthRepository(this._api);

  /// The API's message for a sign-in it found no account for.
  static const _noAccess = 'This account has no access to Moneta.';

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
