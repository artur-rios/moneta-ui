import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';
import 'session_controller.dart';

/// The sign-in page's state: the credentials step, or the second-factor step once Heimdall challenged.
class SignInState {
  const SignInState({
    this.challengeToken,
    this.methods = const <String>[],
    this.problem,
    this.busy = false,
    this.codeResent = false,
  });

  final String? challengeToken;
  final List<String> methods;
  final SignInProblem? problem;
  final bool busy;
  final bool codeResent;

  bool get awaitingCode => challengeToken != null;

  bool get canResend => methods.contains('Email');
}

final signInControllerProvider =
    NotifierProvider.autoDispose<SignInController, SignInState>(
      SignInController.new,
    );

class SignInController extends Notifier<SignInState> {
  @override
  SignInState build() => const SignInState();

  AuthRepository get _auth => ref.read(authRepositoryProvider);

  Future<void> signIn(String email, String password) async {
    state = const SignInState(busy: true);
    await _apply(await _auth.signIn(email, password));
  }

  Future<void> verify({String? code, String? recoveryCode}) async {
    final challenge = state.challengeToken;
    if (challenge == null) {
      return;
    }
    state = SignInState(
      challengeToken: challenge,
      methods: state.methods,
      busy: true,
    );
    await _apply(
      await _auth.verify(challenge, code: code, recoveryCode: recoveryCode),
    );
  }

  Future<void> resendCode() async {
    final challenge = state.challengeToken;
    if (challenge == null) {
      return;
    }
    final problem = await _auth.resendCode(challenge);
    state = SignInState(
      challengeToken: challenge,
      methods: state.methods,
      problem: problem,
      codeResent: problem == null,
    );
  }

  /// The code step of a challenge another page started: account creation's sign-in (UC-02 AF-15).
  void resume(ChallengeIssued challenge) => state = SignInState(
    challengeToken: challenge.challengeToken,
    methods: challenge.methods,
  );

  /// Back to the credentials: Heimdall's challenge expired, or the person wants another account.
  void restart() => state = const SignInState();

  Future<void> _apply(SignInOutcome outcome) async {
    switch (outcome) {
      case SignedIn(:final session):
        // The router leaves the sign-in page as the session starts.
        await ref.read(sessionProvider.notifier).grant(session);
        if (ref.mounted) {
          state = const SignInState();
        }
      case ChallengeIssued(:final challengeToken, :final methods):
        state = SignInState(challengeToken: challengeToken, methods: methods);
      case SignInRefused(:final problem):
        state = SignInState(
          challengeToken: state.challengeToken,
          methods: state.methods,
          problem: problem,
        );
    }
  }
}
