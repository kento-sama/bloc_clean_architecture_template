import '../../../../core/error/app_failure.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../repositories/admin_repository.dart';

/// Saves the settings, and shows them everywhere at once.
class UpdateOrganization {
  const UpdateOrganization(this._admin, this._auth);

  final AdminRepository _admin;
  final AuthRepository _auth;

  Future<void> call({required String name}) async {
    await _admin.updateOrganization(name: name);
    try {
      await _auth.refresh();
    } on AppFailure {
      // The settings are saved. The next refresh brings them.
    }
  }
}
