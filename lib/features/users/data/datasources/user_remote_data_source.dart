import 'package:dio/dio.dart';
import 'package:clean_bloc/core/config/api_endpoints.dart';
import 'package:clean_bloc/core/data/api_response.dart';
import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/users/data/models/user_model.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';

/// Maps user CRUD and relationship changes to Laravel API requests.
class UserRemoteDataSource {
  const UserRemoteDataSource(this._dio);
  final Dio _dio;

  Future<PaginatedResult<User>> list({int length = 10, int page = 1}) async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.users,
      queryParameters: {'per_page': length, 'page': page},
    );
    final body = ApiResponse.object(response.data);
    final paginator = ApiResponse.object(body, field: 'users');
    final items = ApiResponse.list(
      paginator,
      field: 'data',
    ).map((item) => UserModel.fromJson(ApiResponse.object(item))).toList();
    return PaginatedResult<User>(
      items: items,
      currentPage: ApiResponse.integer(
        paginator['current_page'],
        fallback: page,
      ),
      lastPage: ApiResponse.integer(paginator['last_page'], fallback: 1),
      total: ApiResponse.integer(paginator['total'], fallback: items.length),
    );
  }

  Future<void> update(String id, Map<String, Object?> values) async {
    await _dio.patch<Object?>(ApiEndpoints.user(id), data: values);
  }

  Future<void> updateRoles(String id, List<String> roles) async {
    await _dio.put<Object?>(ApiEndpoints.userRoles(id), data: {'roles': roles});
  }

  Future<void> delete(String id) async {
    await _dio.delete<Object?>(ApiEndpoints.user(id));
  }
}
