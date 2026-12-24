import '../entities/pin_person.dart';
import '../entities/sign_in_result.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._auth);

  final AuthRepository _auth;

  Future<SignInResult> call(String email, String password) =>
      _auth.signIn(email, password);
}

/// The second step of a two-factor sign-in.
class VerifyCode {
  const VerifyCode(this._auth);

  final AuthRepository _auth;

  Future<SignInResult> call(String challengeId, String code) =>
      _auth.verifyCode(challengeId, code);
}

/// For somebody whose account is about to be deleted.
class KeepAccount {
  const KeepAccount(this._auth);

  final AuthRepository _auth;

  Future<SignInResult> call(String ticket) => _auth.keepAccount(ticket);
}

class GetPinPeople {
  const GetPinPeople(this._auth);

  final AuthRepository _auth;

  Future<List<PinPerson>> call() => _auth.pinPeople();
}

class SignInWithPin {
  const SignInWithPin(this._auth);

  final AuthRepository _auth;

  Future<SignInResult> call(String userId, String pin) =>
      _auth.signInWithPin(userId, pin);
}
