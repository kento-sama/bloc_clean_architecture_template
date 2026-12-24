import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../error/app_failure.dart';

/// Talks to the API and turns every failure into an [AppFailure].
class ApiClient {
  ApiClient({required String baseUrl, Dio? dio})
    : _dio = dio ?? Dio(),
      _baseUrl = '$baseUrl/api/v1' {
    _dio.options
      ..baseUrl = _baseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers['Accept'] = 'application/json'
      ..headers['X-App-Version'] = AppConfig.version;
  }

  final Dio _dio;
  final String _baseUrl;

  /// The session token of the signed-in person.
  String? token;

  /// Whether the server said that this version of the app is too old. It then
  /// answers only a sign-out.
  final updateRequired = ValueNotifier(false);

  /// Called when the server no longer accepts [token].
  void Function()? onSessionEnded;

  Future<dynamic> get(String path, {Map<String, Object?>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, String>? headers,
  }) => _send('POST', path, data: data, headers: headers);

  Future<dynamic> put(String path, {Object? data}) =>
      _send('PUT', path, data: data);

  Future<dynamic> patch(String path, {Object? data}) =>
      _send('PATCH', path, data: data);

  Future<dynamic> delete(String path, {Object? data}) =>
      _send('DELETE', path, data: data);

  Future<dynamic> getWithHeaders(String path, Map<String, String> headers) =>
      _send('GET', path, headers: headers);

  /// Follows `next_cursor` until the list is complete.
  Future<List<Map<String, dynamic>>> getAllPages(String path) async {
    final rows = <Map<String, dynamic>>[];
    Object? cursor;
    do {
      final body = await _request('GET', path, query: {'cursor': ?cursor});
      rows.addAll((body['data'] as List).cast<Map<String, dynamic>>());
      cursor = body['has_more'] == true ? body['next_cursor'] : null;
    } while (cursor != null);
    return rows;
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    Map<String, String>? headers,
  }) async => (await _request(
    method,
    path,
    data: data,
    query: query,
    headers: headers,
  ))['data'];

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    Map<String, String>? headers,
  }) async {
    final usedToken = token;
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {
            ...?headers,
            if (usedToken != null) 'Authorization': 'Bearer $usedToken',
          },
        ),
      );
      _readUpdateRequired(response);
      final body = response.data;
      return body is Map<String, dynamic> ? body : const {};
    } on DioException catch (exception) {
      if (exception.response case final response?) {
        _readUpdateRequired(response);
      }
      final failure = _failure(exception);
      // A late answer for an old token must not sign out the new person.
      if (failure.code == 'unauthenticated' &&
          usedToken != null &&
          usedToken == token) {
        onSessionEnded?.call();
      }
      throw failure;
    }
  }

  void _readUpdateRequired(Response<dynamic> response) => updateRequired.value =
      response.headers.value('x-app-update-required') != null;

  AppFailure _failure(DioException exception) {
    final response = exception.response;
    if (response == null) return const AppFailure.offline();
    final body = response.data;
    final error = body is Map<String, dynamic> ? body['error'] : null;
    if (error is! Map<String, dynamic>) {
      return AppFailure(
        'server_error',
        'The server could not answer. Please try again.',
        status: response.statusCode,
      );
    }
    final fields = error['fields'];
    return AppFailure(
      error['code'] as String,
      error['message'] as String,
      status: response.statusCode,
      fields: {
        if (fields is Map<String, dynamic>)
          for (final field in fields.entries)
            field.key: (field.value as List).cast<String>(),
      },
    );
  }
}
