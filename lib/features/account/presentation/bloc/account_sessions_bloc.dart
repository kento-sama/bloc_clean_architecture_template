import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/account_sessions.dart';

sealed class AccountSessionsEvent {
  const AccountSessionsEvent();
}

class AccountSessionsRequested extends AccountSessionsEvent {
  const AccountSessionsRequested();
}

class DeviceSignedOut extends AccountSessionsEvent {
  const DeviceSignedOut(this.id);

  final String id;
}

class OtherDevicesSignedOut extends AccountSessionsEvent {
  const OtherDevicesSignedOut();
}

/// Where the person is signed in.
class AccountSessionsBloc
    extends LoadBloc<AccountSessionsEvent, List<AccountSession>> {
  AccountSessionsBloc({
    required GetAccountSessions getSessions,
    required EndAccountSession endSession,
    required EndOtherAccountSessions endOtherSessions,
  }) {
    on<AccountSessionsEvent>(
      (event, emit) => load(emit, () async {
        switch (event) {
          case AccountSessionsRequested():
            break;
          case DeviceSignedOut(:final id):
            await endSession(id);
          case OtherDevicesSignedOut():
            await endOtherSessions();
        }
        return getSessions();
      }),
      // One after the other, so the list is read after every change.
      transformer: sequential(),
    );
  }
}
