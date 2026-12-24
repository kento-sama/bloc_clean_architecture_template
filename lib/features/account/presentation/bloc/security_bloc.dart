import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/two_factor.dart';

sealed class SecurityEvent {
  const SecurityEvent();
}

class SecurityRequested extends SecurityEvent {
  const SecurityRequested();
}

class TwoFactorDisabled extends SecurityEvent {
  const TwoFactorDisabled(this.password);

  final String password;
}

/// Whether two-factor sign-in is on.
class SecurityBloc extends LoadBloc<SecurityEvent, AccountSecurity> {
  SecurityBloc({
    required GetAccountSecurity getSecurity,
    required DisableTwoFactor disableTwoFactor,
  }) {
    on<SecurityEvent>(
      (event, emit) => load(emit, () async {
        if (event case TwoFactorDisabled(:final password)) {
          await disableTwoFactor(password);
        }
        return getSecurity();
      }),
      // One after the other, so the state is read after the change.
      transformer: sequential(),
    );
  }
}
