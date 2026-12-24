import '../entities/new_account.dart';
import '../entities/pin_person.dart';
import '../entities/session_status.dart';
import '../entities/sign_in_result.dart';

/// Signs people in and out, and knows who is signed in.
abstract interface class AuthRepository {
  SessionStatus get status;

  /// Every change of [status]: a sign-in, a sign-out, changed rights, or a
  /// session that the server ended.
  Stream<SessionStatus> get statusChanges;

  Future<void> createOrganization(
    NewAccount account, {
    required String organizationName,
  });

  /// For people whom an owner added by email.
  Future<void> joinOrganization(NewAccount account);

  Future<SignInResult> signIn(String email, String password);

  Future<SignInResult> verifyCode(String challengeId, String code);

  /// Stops the deletion of the account and signs in.
  Future<SignInResult> keepAccount(String ticket);

  /// People who can sign in with a PIN here. Empty on an unknown device.
  Future<List<PinPerson>> pinPeople();

  Future<SignInResult> signInWithPin(String userId, String pin);

  Future<void> resendVerification(String email);

  Future<void> requestPasswordReset(String email);

  /// Continues the session of the last run, also without a connection.
  Future<void> restore();

  /// Gets the rights and the organization from the server again.
  Future<void> refresh();

  /// Forgets the session here, and ends it on the server when possible.
  Future<void> signOut();

  /// Forgets the session here, because the server has already ended it.
  Future<void> endSession(SessionEnd reason);
}
