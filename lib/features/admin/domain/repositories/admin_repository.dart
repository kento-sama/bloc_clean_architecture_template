import '../entities/member.dart';
import '../entities/role.dart';

/// Members, roles and the organization. The server checks every rule.
abstract interface class AdminRepository {
  Future<List<Member>> members();

  Future<void> addMember(MemberDraft draft);

  /// Sends only what differs from [before].
  Future<void> updateMember(Member before, MemberDraft draft);

  Future<void> removeMember(String id);

  Future<List<Role>> roles();

  Future<List<PermissionInfo>> permissions();

  /// A null [id] creates a role.
  Future<void> saveRole({
    required String? id,
    required String name,
    required Set<String> permissions,
  });

  Future<void> deleteRole(String id);

  Future<void> updateOrganization({required String name});
}
