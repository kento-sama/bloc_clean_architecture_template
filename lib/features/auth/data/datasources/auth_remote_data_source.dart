import 'dart:io';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/new_account.dart';
import '../models/pin_person_model.dart';
import '../models/sign_in_model.dart';

/// The app never talks to central-auth. Our API does, and hands out its own
/// session token.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._api);

  final ApiClient _api;

  /// Sends [token] with every request from now on, of all features.
  void useToken(String? token) => _api.token = token;

  /// Calls [callback] when the server no longer accepts the token.
  void onSessionEnded(void Function() callback) =>
      _api.onSessionEnded = callback;

  Future<void> createOrganization(NewAccount account, String name) => _api.post(
    '/auth/register',
    data: {..._account(account), 'organization_name': name},
  );

  Future<void> joinOrganization(NewAccount account) =>
      _api.post('/auth/join', data: _account(account));

  Future<SignInModel> signIn({
    required String email,
    required String password,
    required String installationId,
  }) => _signIn('/auth/login', {
    'email': email,
    'password': password,
    'device': {
      'installation_id': installationId,
      'name': Platform.localHostname.isEmpty
          ? Platform.operatingSystem
          : Platform.localHostname,
      'platform': Platform.operatingSystem,
    },
  });

  Future<SignInModel> verifyCode(String challengeId, String code) => _signIn(
    '/auth/two-factor/verify',
    {'challenge_id': challengeId, 'code': code},
  );

  Future<SignInModel> keepAccount(String ticket) =>
      _signIn('/auth/keep-account', {'ticket': ticket});

  Future<SignInModel> signInWithPin({
    required String userId,
    required String pin,
    required String deviceToken,
  }) => _signIn('/auth/pin-login', {
    'user_id': userId,
    'pin': pin,
  }, headers: _device(deviceToken));

  Future<List<PinPersonModel>> pinPeople(String deviceToken) async {
    final people = await _api.getWithHeaders(
      '/auth/pin-members',
      _device(deviceToken),
    ) as List;
    return [
      for (final json in people.cast<Map<String, dynamic>>())
        PinPersonModel.fromJson(json),
    ];
  }

  Future<void> resendVerification(String email) =>
      _api.post('/auth/email/resend', data: {'email': email});

  Future<void> requestPasswordReset(String email) =>
      _api.post('/auth/password/forgot', data: {'email': email});

  /// The newest rights and organization of the signed-in person.
  Future<Map<String, dynamic>> context() async =>
      await _api.get('/me') as Map<String, dynamic>;

  Future<void> signOut() => _api.post('/auth/logout');

  Future<SignInModel> _signIn(
    String path,
    Map<String, Object?> data, {
    Map<String, String>? headers,
  }) async => SignInModel.fromJson(
    await _api.post(path, data: data, headers: headers) as Map<String, dynamic>,
  );

  Map<String, String> _device(String token) => {'X-Device-Token': token};

  Map<String, Object?> _account(NewAccount account) => {
    'first_name': account.firstName,
    'last_name': account.lastName,
    'email': account.email,
    'password': account.password,
    'password_confirmation': account.passwordConfirmation,
  };
}
