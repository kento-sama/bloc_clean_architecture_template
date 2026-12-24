import '../entities/role.dart';
import '../repositories/admin_repository.dart';

class GetRoles {
  const GetRoles(this._admin);

  final AdminRepository _admin;

  Future<List<Role>> call() => _admin.roles();
}

/// All permissions that a role can have.
class GetPermissions {
  const GetPermissions(this._admin);

  final AdminRepository _admin;

  Future<List<PermissionInfo>> call() => _admin.permissions();
}

class SaveRole {
  const SaveRole(this._admin);

  final AdminRepository _admin;

  /// A null [id] creates a role.
  Future<void> call({
    required String? id,
    required String name,
    required Set<String> permissions,
  }) => _admin.saveRole(id: id, name: name, permissions: permissions);
}

class DeleteRole {
  const DeleteRole(this._admin);

  final AdminRepository _admin;

  Future<void> call(String id) => _admin.deleteRole(id);
}
