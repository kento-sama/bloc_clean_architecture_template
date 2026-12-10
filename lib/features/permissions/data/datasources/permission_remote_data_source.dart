import 'package:dio/dio.dart';
import 'package:clean_bloc/core/config/api_endpoints.dart';
import 'package:clean_bloc/core/data/api_response.dart';
import 'package:clean_bloc/features/permissions/data/models/permission_model.dart';
import 'package:clean_bloc/features/permissions/domain/entities/permission.dart';

/// Translates permission operations to the Laravel REST endpoints.
class PermissionRemoteDataSource {
  const PermissionRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Permission>> list() async {
    final response = await _dio.get<Object?>(ApiEndpoints.permissions);
    return ApiResponse.list(response.data, field: 'permissions')
        .map((item) => PermissionModel.fromJson(ApiResponse.object(item)))
        .toList();
  }

  Future<void> create(Map<String, Object?> values) async {
    await _dio.post<Object?>(ApiEndpoints.permissions, data: values);
  }

  Future<void> update(String id, Map<String, Object?> values) async {
    await _dio.patch<Object?>(ApiEndpoints.permission(id), data: values);
  }

  Future<void> delete(String id) async {
    await _dio.delete<Object?>(ApiEndpoints.permission(id));
  }
}
