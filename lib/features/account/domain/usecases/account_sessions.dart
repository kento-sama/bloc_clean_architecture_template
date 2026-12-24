import '../entities/account.dart';
import '../repositories/account_repository.dart';

class GetAccountSessions {
  const GetAccountSessions(this._account);

  final AccountRepository _account;

  Future<List<AccountSession>> call() => _account.sessions();
}

class EndAccountSession {
  const EndAccountSession(this._account);

  final AccountRepository _account;

  Future<void> call(String id) => _account.endSession(id);
}

/// Every session except the one of this device.
class EndOtherAccountSessions {
  const EndOtherAccountSessions(this._account);

  final AccountRepository _account;

  Future<void> call() => _account.endOtherSessions();
}
