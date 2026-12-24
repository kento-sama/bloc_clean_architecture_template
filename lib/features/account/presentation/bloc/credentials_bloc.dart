import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/usecases/credentials.dart';

sealed class CredentialsEvent {
  const CredentialsEvent();
}

class PasswordChanged extends CredentialsEvent {
  const PasswordChanged({
    required this.current,
    required this.password,
    required this.confirmation,
  });

  final String current;
  final String password;
  final String confirmation;
}

class PinChanged extends CredentialsEvent {
  const PinChanged(this.pin);

  final String pin;
}

class CredentialsBloc extends SubmitBloc<CredentialsEvent, void> {
  CredentialsBloc({
    required ChangePassword changePassword,
    required SetPin setPin,
  }) {
    on<CredentialsEvent>(
      (event, emit) => submit(
        emit,
        () => switch (event) {
          PasswordChanged() => changePassword(
            current: event.current,
            password: event.password,
            confirmation: event.confirmation,
          ),
          PinChanged(:final pin) => setPin(pin),
        },
      ),
      transformer: droppable(),
    );
  }
}
