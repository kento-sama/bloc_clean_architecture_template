import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/permissions/domain/entities/permission.dart';

abstract interface class PermissionRepository {
  Future<PaginatedResult<Permission>> list({int length = 10, int page = 1});
  Future<void> create(Map<String, Object?> values);
  Future<void> update(String id, Map<String, Object?> values);
  Future<void> delete(String id);
}
