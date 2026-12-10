import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/domain/repositories/user_repository.dart';

class LoadUsers {
  const LoadUsers(this._repository);
  final UserRepository _repository;
  Future<PaginatedResult<User>> call({int length = 10, int page = 1}) =>
      _repository.list(length: length, page: page);
}

class UpdateUser {
  const UpdateUser(this._repository);
  final UserRepository _repository;
  Future<void> call(String id, Map<String, Object?> values) =>
      _repository.update(id, values);
}

class DeleteUser {
  const DeleteUser(this._repository);
  final UserRepository _repository;
  Future<void> call(String id) => _repository.delete(id);
}

class UpdateUserRoles {
  const UpdateUserRoles(this._repository);
  final UserRepository _repository;
  Future<void> call(String id, List<String> roles) =>
      _repository.updateRoles(id, roles);
}
