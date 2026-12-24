import '../entities/account.dart';
import '../entities/deletion.dart';

/// The settings of the person's central-auth account, reached through our API.
/// All of them need a password session and a connection.
abstract interface class AccountRepository {
  Future<AccountSecurity> security();

  Future<void> changePassword({
    required String current,
    required String password,
    required String confirmation,
  });

  /// Returns the secret for the authenticator app. Null for email codes, which
  /// work at once.
  Future<String?> enableTwoFactor(String password, String method);

  /// Returns the recovery codes. They are shown once.
  Future<List<String>> confirmTwoFactor(String code);

  Future<void> disableTwoFactor(String password);

  Future<List<AccountSession>> sessions();

  Future<void> endSession(String id);

  Future<void> endOtherSessions();

  /// The own PIN for quick sign-in on the devices of this organization.
  Future<void> setPin(String pin);

  Future<DeletionPreview> previewDeletion();

  /// Ends every session at once. Returns the day of the deletion. Until then
  /// the person can sign in and keep the account.
  Future<DateTime> requestDeletion(
    String password, {
    required bool deletesOrganization,
  });
}
