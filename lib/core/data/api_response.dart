/// Strict, reusable helpers for adapting untrusted JSON API responses.
class ApiResponse {
  const ApiResponse._();

  static Map<String, Object?> object(Object? value, {String? field}) {
    final candidate = field == null ? value : object(value, field: null)[field];
    if (candidate is Map) {
      return Map<String, Object?>.from(candidate);
    }
    throw FormatException(
      'The API returned an invalid${field == null ? '' : ' $field'} object.',
    );
  }

  static List<Object?> list(Object? value, {String? field}) {
    final candidate = field == null ? value : object(value, field: null)[field];
    if (candidate is List) return List<Object?>.from(candidate);
    throw FormatException(
      'The API returned an invalid${field == null ? '' : ' $field'} list.',
    );
  }

  static String requiredString(
    Map<String, Object?> value,
    String field, {
    bool nonEmpty = true,
  }) {
    final candidate = value[field];
    if (candidate is String && (!nonEmpty || candidate.isNotEmpty)) {
      return candidate;
    }
    throw FormatException('The API did not return a valid $field.');
  }

  static int integer(Object? value, {required int fallback}) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? fallback;
}
