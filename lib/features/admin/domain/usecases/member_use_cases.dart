import '../../../../core/error/app_failure.dart';
import '../entities/member.dart';
import '../repositories/admin_repository.dart';

class GetMembers {
  const GetMembers(this._admin);

  final AdminRepository _admin;

  Future<List<Member>> call() => _admin.members();
}

class SaveMember {
  const SaveMember(this._admin);

  final AdminRepository _admin;

  /// Without [before] this adds a member.
  Future<void> call(MemberDraft draft, {Member? before}) async {
    if (draft.roleId == null) {
      throw const AppFailure(
        'role_missing',
        'Somebody who can see roles must choose one.',
      );
    }
    await (before == null
        ? _admin.addMember(draft)
        : _admin.updateMember(before, draft));
  }
}

class RemoveMember {
  const RemoveMember(this._admin);

  final AdminRepository _admin;

  Future<void> call(String id) => _admin.removeMember(id);
}
