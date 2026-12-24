import '../entities/session_status.dart';
import '../repositories/auth_repository.dart';

/// Who is signed in, now and after every change.
class WatchSession {
  const WatchSession(this._auth);

  final AuthRepository _auth;

  Stream<SessionStatus> call() => _auth.statusChanges;
}

class RestoreSession {
  const RestoreSession(this._auth);

  final AuthRepository _auth;

  Future<void> call() => _auth.restore();
}

/// Gets changed rights. The app does this now and then, because somebody else
/// may change them.
class RefreshSession {
  const RefreshSession(this._auth);

  final AuthRepository _auth;

  Future<void> call() => _auth.refresh();
}

class SignOut {
  const SignOut(this._auth);

  final AuthRepository _auth;

  Future<void> call() => _auth.signOut();
}
