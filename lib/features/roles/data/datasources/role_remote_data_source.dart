import 'package:dio/dio.dart';
import 'package:clean_bloc/core/config/api_endpoints.dart';
import 'package:clean_bloc/core/data/api_response.dart';
import 'package:clean_bloc/features/roles/data/models/role_model.dart';
import 'package:clean_bloc/features/roles/domain/entities/role.dart';

/// Handles role CRUD plus the separate role-permission relationship endpoint.
class RoleRemoteDataSource {
  const RoleRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Role>> list() async {
    final response = await _dio.get<Object?>(ApiEndpoints.roles);
    return ApiResponse.list(
      response.data,
      field: 'roles',
    ).map((item) => RoleModel.fromJson(ApiResponse.object(item))).toList();
  }

  Future<void> create(Map<String, Object?> values) async {
    await _dio.post<Object?>(ApiEndpoints.roles, data: values);
  }

  Future<void> update(String id, Map<String, Object?> values) async {
    await _dio.patch<Object?>(ApiEndpoints.role(id), data: values);
  }

  Future<void> delete(String id) async {
    await _dio.delete<Object?>(ApiEndpoints.role(id));
  }
}
