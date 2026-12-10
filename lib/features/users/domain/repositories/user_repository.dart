import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';

abstract interface class UserRepository {
  Future<PaginatedResult<User>> list({int length = 10, int page = 1});
  Future<void> update(String id, Map<String, Object?> values);
  Future<void> updateRoles(String id, List<String> roles);
  Future<void> delete(String id);
}
