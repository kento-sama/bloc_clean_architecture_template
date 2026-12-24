import '../entities/new_account.dart';
import '../repositories/auth_repository.dart';

class CreateOrganization {
  const CreateOrganization(this._auth);

  final AuthRepository _auth;

  Future<void> call(NewAccount account, {required String organizationName}) =>
      _auth.createOrganization(account, organizationName: organizationName);
}

class JoinOrganization {
  const JoinOrganization(this._auth);

  final AuthRepository _auth;

  Future<void> call(NewAccount account) => _auth.joinOrganization(account);
}

class ResendVerification {
  const ResendVerification(this._auth);

  final AuthRepository _auth;

  Future<void> call(String email) => _auth.resendVerification(email);
}

class RequestPasswordReset {
  const RequestPasswordReset(this._auth);

  final AuthRepository _auth;

  Future<void> call(String email) => _auth.requestPasswordReset(email);
}
