/// An expected problem with a stable [code] and a message that can be shown.
class AppFailure implements Exception {
  const AppFailure(
    this.code,
    this.message, {
    this.status,
    this.fields = const {},
  });

  const AppFailure.offline()
    : this('offline', 'No connection. Check the internet and try again.');

  final String code;
  final String message;
  final int? status;
  final Map<String, List<String>> fields;

  /// Text for a form: the first field message when there is one.
  static String describe(Object error) => error is AppFailure
      ? (error.fields.values.expand((messages) => messages).firstOrNull ??
            error.message)
      : 'Something went wrong. Please try again.';

  @override
  String toString() => 'AppFailure($code: $message)';
}
