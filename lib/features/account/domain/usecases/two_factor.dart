import '../entities/account.dart';
import '../repositories/account_repository.dart';

class GetAccountSecurity {
  const GetAccountSecurity(this._account);

  final AccountRepository _account;

  Future<AccountSecurity> call() => _account.security();
}

/// Returns the secret for an authenticator app, which [ConfirmTwoFactor] must
/// then confirm. Null for email codes, which work at once.
class EnableTwoFactor {
  const EnableTwoFactor(this._account);

  final AccountRepository _account;

  Future<String?> call({required String password, required String method}) =>
      _account.enableTwoFactor(password, method);
}

/// Returns the recovery codes. They are shown once.
class ConfirmTwoFactor {
  const ConfirmTwoFactor(this._account);

  final AccountRepository _account;

  Future<List<String>> call(String code) => _account.confirmTwoFactor(code);
}

class DisableTwoFactor {
  const DisableTwoFactor(this._account);

  final AccountRepository _account;

  Future<void> call(String password) => _account.disableTwoFactor(password);
}
