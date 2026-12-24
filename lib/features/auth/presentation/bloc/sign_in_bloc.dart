import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/entities/sign_in_result.dart';
import '../../domain/usecases/sign_in.dart';

sealed class SignInEvent {
  const SignInEvent();
}

class PasswordSubmitted extends SignInEvent {
  const PasswordSubmitted(this.email, this.password);

  final String email;
  final String password;
}

class CodeSubmitted extends SignInEvent {
  const CodeSubmitted(this.challengeId, this.code);

  final String challengeId;
  final String code;
}

class PinSubmitted extends SignInEvent {
  const PinSubmitted(this.userId, this.pin);

  final String userId;
  final String pin;
}

class KeepAccountChosen extends SignInEvent {
  const KeepAccountChosen(this.ticket);

  final String ticket;
}

/// The person starts again, so the last error is of no use any more.
class SignInErrorCleared extends SignInEvent {
  const SignInErrorCleared();
}

/// All ways to sign in. The session itself arrives in the SessionBloc, so a
/// screen only handles the results that need another step.
class SignInBloc extends SubmitBloc<SignInEvent, SignInResult> {
  SignInBloc({
    required SignIn signIn,
    required VerifyCode verifyCode,
    required SignInWithPin signInWithPin,
    required KeepAccount keepAccount,
  }) {
    on<SignInEvent>((event, emit) async {
      switch (event) {
        case PasswordSubmitted(:final email, :final password):
          await submit(emit, () => signIn(email, password));
        case CodeSubmitted(:final challengeId, :final code):
          await submit(emit, () => verifyCode(challengeId, code));
        case PinSubmitted(:final userId, :final pin):
          await submit(emit, () => signInWithPin(userId, pin));
        case KeepAccountChosen(:final ticket):
          await submit(emit, () => keepAccount(ticket));
        case SignInErrorCleared():
          emit(const SubmitState());
      }
    }, transformer: droppable());
  }
}
