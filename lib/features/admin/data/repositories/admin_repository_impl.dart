import '../../domain/entities/member.dart';
import '../../domain/entities/role.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_data_source.dart';

class AdminRepositoryImpl implements AdminRepository {
  const AdminRepositoryImpl(this._remote);

  final AdminRemoteDataSource _remote;

  @override
  Future<List<Member>> members() => _remote.members();

  @override
  Future<void> addMember(MemberDraft draft) => _remote.addMember({
    'name': draft.name,
    'role_id': draft.roleId,
    if (draft.email != null) 'email': draft.email,
    if (draft.pin != null) 'pin': draft.pin,
    if (draft.permissions.isNotEmpty) 'permissions': draft.permissions.toList(),
  });

  @override
  Future<void> updateMember(Member before, MemberDraft draft) async {
    final samePermissions =
        before.permissions.length == draft.permissions.length &&
        before.permissions.containsAll(draft.permissions);
    final changes = {
      if (draft.name != before.name) 'name': draft.name,
      if (draft.email != before.email) 'email': draft.email,
      if (draft.roleId != before.roleId) 'role_id': draft.roleId,
      if (draft.pin != null) 'pin': draft.pin,
      if (!samePermissions) 'permissions': draft.permissions.toList(),
      if (draft.isActive != before.isActive)
        'status': draft.isActive ? 'active' : 'inactive',
    };
    if (changes.isNotEmpty) await _remote.updateMember(before.id, changes);
  }

  @override
  Future<void> removeMember(String id) => _remote.removeMember(id);

  @override
  Future<List<Role>> roles() => _remote.roles();

  @override
  Future<List<PermissionInfo>> permissions() => _remote.permissions();

  @override
  Future<void> saveRole({
    required String? id,
    required String name,
    required Set<String> permissions,
  }) {
    final data = {'name': name, 'permissions': permissions.toList()};
    return id == null ? _remote.addRole(data) : _remote.updateRole(id, data);
  }

  @override
  Future<void> deleteRole(String id) => _remote.deleteRole(id);

  @override
  Future<void> updateOrganization({required String name}) =>
      _remote.updateOrganization({'name': name});
}
