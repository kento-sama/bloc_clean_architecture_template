import 'package:dio/dio.dart';

/// Converts transport and parsing failures into messages suitable for the UI.
String errorMessage(Object error) {
  if (error is DioException) {
    final body = error.response?.data;
    if (body is Map) {
      final message = body['message'];
      if (message is String && message.isNotEmpty) return message;
      final errors = body['errors'];
      if (errors is Map) {
        for (final messages in errors.values) {
          if (messages is List && messages.isNotEmpty) {
            return messages.first.toString();
          }
        }
      }
    }
    if (error.response?.statusCode == 403) {
      return 'The server denied this action. Check the user permissions.';
    }
    if (error.response?.statusCode == 401) {
      return 'Your session expired. Please sign in again.';
    }
    if (error.response?.statusCode == 404) {
      return 'The requested resource was not found.';
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'The request timed out. Check your connection and try again.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Could not reach the API. Check your connection and try again.';
    }
    return 'The server could not complete this request.';
  }
  if (error is FormatException) return error.message;
  return error.toString();
}
