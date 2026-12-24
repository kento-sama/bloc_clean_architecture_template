import '../../domain/entities/account.dart';
import '../../domain/entities/deletion.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this._remote);

  final AccountRemoteDataSource _remote;

  @override
  Future<AccountSecurity> security() => _remote.security();

  @override
  Future<void> changePassword({
    required String current,
    required String password,
    required String confirmation,
  }) => _remote.changePassword(
    current: current,
    password: password,
    confirmation: confirmation,
  );

  @override
  Future<String?> enableTwoFactor(String password, String method) =>
      _remote.enableTwoFactor(password, method);

  @override
  Future<List<String>> confirmTwoFactor(String code) =>
      _remote.confirmTwoFactor(code);

  @override
  Future<void> disableTwoFactor(String password) =>
      _remote.disableTwoFactor(password);

  @override
  Future<List<AccountSession>> sessions() => _remote.sessions();

  @override
  Future<void> endSession(String id) => _remote.endSession(id);

  @override
  Future<void> endOtherSessions() => _remote.endOtherSessions();

  @override
  Future<void> setPin(String pin) => _remote.setPin(pin);

  @override
  Future<DeletionPreview> previewDeletion() => _remote.previewDeletion();

  @override
  Future<DateTime> requestDeletion(
    String password, {
    required bool deletesOrganization,
  }) => _remote.requestDeletion(
    password,
    deletesOrganization: deletesOrganization,
  );
}
