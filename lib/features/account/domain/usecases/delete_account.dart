import '../../../../core/error/app_failure.dart';
import '../../../auth/domain/entities/session_status.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../entities/deletion.dart';
import '../repositories/account_repository.dart';

/// What [DeleteAccount] would delete.
class PreviewDeletion {
  const PreviewDeletion(this._account);

  final AccountRepository _account;

  Future<DeletionPreview> call() => _account.previewDeletion();
}

/// Asks for the deletion and signs the person out, because the server ends all
/// their sessions.
class DeleteAccount {
  const DeleteAccount(this._account, this._auth);

  final AccountRepository _account;
  final AuthRepository _auth;

  /// [deletesOrganization] is what the person has agreed to.
  Future<DeletionResult> call(
    String password, {
    required bool deletesOrganization,
  }) async {
    final DateTime dueAt;
    try {
      dueAt = await _account.requestDeletion(
        password,
        deletesOrganization: deletesOrganization,
      );
    } on AppFailure catch (failure) {
      if (failure.code != 'deletion_changed') rethrow;
      return DeletionChanged(failure.message);
    }
    await _auth.endSession(
      EndedByDeletion(dueAt: dueAt, deletesOrganization: deletesOrganization),
    );
    return const DeletionStarted();
  }
}
