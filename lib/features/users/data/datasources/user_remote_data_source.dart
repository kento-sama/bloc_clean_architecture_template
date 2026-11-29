import 'package:dio/dio.dart';
import 'package:clean_bloc/core/config/api_endpoints.dart';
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
      queryParameters: {'length': length, 'page': page},
    );
    final body = response.data;
    final payload = _unwrap(body);
    if (payload is! List) {
      throw const FormatException('The users API returned an invalid page.');
    }
    final items = payload.map(_asMap).map(UserModel.fromJson).toList();
    final meta = body is Map && body['meta'] is Map
        ? Map<String, Object?>.from(body['meta'] as Map)
        : const <String, Object?>{};
    return PaginatedResult<User>(
      items: items,
      currentPage: _intFrom(meta['current_page'], page),
      lastPage: _intFrom(meta['last_page'], 1),
      total: _intFrom(meta['total'], items.length),
    );
  }

  Future<void> create(Map<String, Object?> values) async {
    await _dio.post<Object?>(ApiEndpoints.users, data: values);
  }

  Future<void> update(String id, Map<String, Object?> values) async {
    await _dio.put<Object?>(ApiEndpoints.user(id), data: values);
  }

  Future<void> assignRoles(String id, List<String> roles) async {
    // Roles and direct permissions have separate endpoints and payload keys.
    await _dio.post<Object?>(
      ApiEndpoints.userRoles(id),
      data: {'roles': roles},
    );
  }

  Future<void> unassignRoles(String id, List<String> roles) async {
    await _dio.delete<Object?>(
      ApiEndpoints.userRoles(id),
      data: {'roles': roles},
    );
  }

  Future<void> grantPermissions(String id, List<String> permissions) async {
    await _dio.post<Object?>(
      ApiEndpoints.userPermissions(id),
      data: {'permissions': permissions},
    );
  }

  Future<void> revokePermissions(String id, List<String> permissions) async {
    await _dio.delete<Object?>(
      ApiEndpoints.userPermissions(id),
      data: {'permissions': permissions},
    );
  }

  Future<void> delete(String id) async {
    await _dio.delete<Object?>(ApiEndpoints.user(id));
  }

  Object? _unwrap(Object? value) =>
      value is Map && value.containsKey('data') ? value['data'] : value;

  int _intFrom(Object? value, int fallback) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? fallback;

  Map<String, Object?> _asMap(Object? value) {
    if (value is Map) return Map<String, Object?>.from(value);
    throw const FormatException('The users API returned an invalid record.');
  }
}
