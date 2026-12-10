import 'package:clean_bloc/features/users/data/datasources/user_remote_data_source.dart';
import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl(this._remote);
  final UserRemoteDataSource _remote;

  @override
  Future<PaginatedResult<User>> list({int length = 10, int page = 1}) =>
      _remote.list(length: length, page: page);
  @override
  Future<void> update(String id, Map<String, Object?> values) =>
      _remote.update(id, values);
  @override
  Future<void> updateRoles(String id, List<String> roles) =>
      _remote.updateRoles(id, roles);
  @override
  Future<void> delete(String id) => _remote.delete(id);
}
