import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/usecases/sign_up.dart';

sealed class EmailEvent {
  const EmailEvent(this.email);

  final String email;
}

class VerificationRequested extends EmailEvent {
  const VerificationRequested(super.email);
}

class PasswordResetRequested extends EmailEvent {
  const PasswordResetRequested(super.email);
}

/// Asks the server to send an email with a link.
class EmailBloc extends SubmitBloc<EmailEvent, void> {
  EmailBloc({
    required ResendVerification resendVerification,
    required RequestPasswordReset requestPasswordReset,
  }) {
    on<EmailEvent>(
      (event, emit) => submit(
        emit,
        () => switch (event) {
          VerificationRequested(:final email) => resendVerification(email),
          PasswordResetRequested(:final email) => requestPasswordReset(email),
        },
      ),
      transformer: droppable(),
    );
  }
}
