import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/usecases/two_factor.dart';

class TwoFactorEnabled {
  const TwoFactorEnabled({required this.method, required this.password});

  /// `email` or `authenticator`.
  final String method;
  final String password;
}

/// The first step. The result is the secret for an authenticator app, or null
/// when nothing is left to do.
class EnableTwoFactorBloc extends SubmitBloc<TwoFactorEnabled, String?> {
  EnableTwoFactorBloc(EnableTwoFactor enableTwoFactor) {
    on<TwoFactorEnabled>(
      (event, emit) => submit(
        emit,
        () => enableTwoFactor(password: event.password, method: event.method),
      ),
      transformer: droppable(),
    );
  }
}

class TwoFactorConfirmed {
  const TwoFactorConfirmed(this.code);

  final String code;
}

/// The second step, for an authenticator app. The result is the recovery codes.
class ConfirmTwoFactorBloc
    extends SubmitBloc<TwoFactorConfirmed, List<String>> {
  ConfirmTwoFactorBloc(ConfirmTwoFactor confirmTwoFactor) {
    on<TwoFactorConfirmed>(
      (event, emit) => submit(emit, () => confirmTwoFactor(event.code)),
      transformer: droppable(),
    );
  }
}
