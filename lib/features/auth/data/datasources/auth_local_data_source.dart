import 'dart:convert';

import '../../../../core/ids.dart';
import '../../../../core/storage/secure_store.dart';
import '../models/session_model.dart';

/// What this device remembers, in its secure storage.
class AuthLocalDataSource {
  const AuthLocalDataSource(this._store);

  static const _sessionKey = 'session';
  static const _deviceTokenKey = 'device_token';
  static const _installationKey = 'installation_id';

  final SecureStore _store;

  Future<SessionModel?> session() async {
    final stored = await _store.read(_sessionKey);
    if (stored == null) return null;
    try {
      return SessionModel.fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } on Object {
      // Written by an incompatible version. Signing in again fixes it.
      await saveSession(null);
      return null;
    }
  }

  Future<void> saveSession(SessionModel? session) => _store.write(
    _sessionKey,
    session == null ? null : jsonEncode(session.toJson()),
  );

  /// Null until somebody has signed in with a password here.
  Future<String?> deviceToken() => _store.read(_deviceTokenKey);

  Future<void> saveDeviceToken(String token) =>
      _store.write(_deviceTokenKey, token);

  /// Identifies this installation, not the person or the hardware.
  Future<String> installationId() async {
    final existing = await _store.read(_installationKey);
    if (existing != null) return existing;
    final id = newId();
    await _store.write(_installationKey, id);
    return id;
  }
}
