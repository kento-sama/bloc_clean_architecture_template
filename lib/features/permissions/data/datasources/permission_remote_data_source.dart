import 'package:dio/dio.dart';
import 'package:clean_bloc/core/config/api_endpoints.dart';
import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/permissions/data/models/permission_model.dart';
import 'package:clean_bloc/features/permissions/domain/entities/permission.dart';

/// Translates permission operations to the Laravel REST endpoints.
class PermissionRemoteDataSource {
  const PermissionRemoteDataSource(this._dio);
  final Dio _dio;

  Future<PaginatedResult<Permission>> list({
    int length = 10,
    int page = 1,
  }) async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.permissions,
      queryParameters: {'length': length, 'page': page},
    );
    final body = response.data;
    final payload = _unwrap(body);
    if (payload is! List) {
      throw const FormatException(
        'The permissions API returned an invalid page.',
      );
    }
    final items = payload.map(_asMap).map(PermissionModel.fromJson).toList();
    final meta = body is Map && body['meta'] is Map
        ? Map<String, Object?>.from(body['meta'] as Map)
        : const <String, Object?>{};
    return PaginatedResult<Permission>(
      items: items,
      currentPage: _intFrom(meta['current_page'], page),
      lastPage: _intFrom(meta['last_page'], 1),
      total: _intFrom(meta['total'], items.length),
    );
  }

  Future<void> create(Map<String, Object?> values) async {
    await _dio.post<Object?>(ApiEndpoints.permissions, data: values);
  }

  Future<void> update(String id, Map<String, Object?> values) async {
    await _dio.put<Object?>(ApiEndpoints.permission(id), data: values);
  }

  Future<void> delete(String id) async {
    await _dio.delete<Object?>(ApiEndpoints.permission(id));
  }

  Object? _unwrap(Object? value) =>
      value is Map && value.containsKey('data') ? value['data'] : value;

  int _intFrom(Object? value, int fallback) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? fallback;

  Map<String, Object?> _asMap(Object? value) {
    if (value is Map) return Map<String, Object?>.from(value);
    throw const FormatException(
      'The permissions API returned an invalid record.',
    );
  }
}
