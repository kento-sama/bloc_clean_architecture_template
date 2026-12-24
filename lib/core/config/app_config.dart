import 'package:envied/envied.dart';
import 'package:flutter/foundation.dart';

part 'app_config.g.dart';

/// The settings of the app. The values come from `.env`. After a change there,
/// run `dart run build_runner build`.
///
/// They end up in the finished app, where anybody can read them. So a secret
/// does not belong here.
@Envied(requireEnvFile: true)
abstract final class AppConfig {
  /// The server asks for an update when this is too old. It must be the version
  /// in pubspec.yaml, which `app_version_test` checks.
  static const version = '1.0.0';

  /// Quick sign-in with digits on a shared device. Set PIN_SIGN_IN in the API
  /// to the same.
  @EnviedField(varName: 'PIN_SIGN_IN')
  static const bool pinSignIn = _AppConfig.pinSignIn;

  @EnviedField(varName: 'API_BASE_URL')
  static const String _apiBaseUrl = _AppConfig._apiBaseUrl;

  /// Refuses plain HTTP outside debug builds, so a release can never send a
  /// password or token in the clear.
  static String get apiBaseUrl {
    final uri = Uri.parse(_apiBaseUrl);
    if (!uri.isScheme('https') && !kDebugMode) {
      throw StateError('API_BASE_URL must use https in release builds.');
    }
    return _apiBaseUrl.endsWith('/')
        ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1)
        : _apiBaseUrl;
  }
}
