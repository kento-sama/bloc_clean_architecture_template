import '../../../../core/network/api_client.dart';
import '../models/member_model.dart';
import '../models/role_model.dart';

class AdminRemoteDataSource {
  const AdminRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<MemberModel>> members() async => [
    for (final json in await _api.getAllPages('/members'))
      MemberModel.fromJson(json),
  ];

  Future<void> addMember(Map<String, Object?> data) =>
      _api.post('/members', data: data);

  Future<void> updateMember(String id, Map<String, Object?> changes) =>
      _api.patch('/members/$id', data: changes);

  Future<void> removeMember(String id) => _api.delete('/members/$id');

  Future<List<RoleModel>> roles() async => [
    for (final json in await _list('/roles')) RoleModel.fromJson(json),
  ];

  Future<List<PermissionInfoModel>> permissions() async => [
    for (final json in await _list('/permissions'))
      PermissionInfoModel.fromJson(json),
  ];

  Future<void> addRole(Map<String, Object?> data) =>
      _api.post('/roles', data: data);

  Future<void> updateRole(String id, Map<String, Object?> data) =>
      _api.patch('/roles/$id', data: data);

  Future<void> deleteRole(String id) => _api.delete('/roles/$id');

  Future<void> updateOrganization(Map<String, Object?> data) =>
      _api.patch('/organization', data: data);

  Future<List<Map<String, dynamic>>> _list(String path) async =>
      ((await _api.get(path)) as List).cast<Map<String, dynamic>>();
}
