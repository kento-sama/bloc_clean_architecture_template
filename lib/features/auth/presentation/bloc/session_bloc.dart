import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/session_status.dart';
import '../../domain/usecases/session.dart';

sealed class SessionEvent {
  const SessionEvent();
}

/// The app starts.
class SessionStarted extends SessionEvent {
  const SessionStarted();
}

class SessionRefreshRequested extends SessionEvent {
  const SessionRefreshRequested();
}

class SignOutRequested extends SessionEvent {
  const SignOutRequested();
}

/// Who is signed in. There is one for the whole app. The router and all rights
/// follow it.
class SessionBloc extends Bloc<SessionEvent, SessionStatus> {
  SessionBloc({
    required WatchSession watchSession,
    required RestoreSession restoreSession,
    required RefreshSession refreshSession,
    required SignOut signOut,
  }) : super(const SessionUnknown()) {
    on<SessionStarted>((event, emit) async {
      // Sign-ins, sign-outs and ended sessions all arrive here.
      final changes = emit.forEach(watchSession(), onData: (status) => status);
      await restoreSession();
      await changes;
    });
    on<SessionRefreshRequested>((event, emit) async {
      try {
        await refreshSession();
      } on AppFailure {
        // Offline, or the session ended, which arrives as a change.
      }
    }, transformer: droppable());
    on<SignOutRequested>((event, emit) => signOut(), transformer: droppable());
  }
}
