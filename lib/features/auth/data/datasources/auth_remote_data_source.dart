import 'package:dio/dio.dart';
import 'package:clean_bloc/core/config/api_endpoints.dart';
import 'package:clean_bloc/core/data/api_response.dart';
import 'package:clean_bloc/features/auth/data/models/auth_user_model.dart';
import 'package:clean_bloc/features/auth/domain/entities/auth_user.dart';
import 'package:clean_bloc/features/auth/domain/entities/two_factor_setup.dart';
import 'package:clean_bloc/features/auth/data/models/two_factor_setup_model.dart';

/// Maps the Laravel authentication JSON contract into a domain user.
class AuthRemoteDataSource {
  // This data source owns HTTP requests and maps Laravel JSON envelopes.
  const AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<
    ({
      ({String accessToken, String refreshToken, AuthUser user})? session,
      String? challengeToken,
    })
  >
  login(String email, String password) async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.authLogin,
      data: {'email': email, 'password': password},
    );
    final body = ApiResponse.object(response.data);
    final twoFactor = body['two_factor'];
    final challengeToken = twoFactor is Map
        ? twoFactor['challenge_token']
        : body['challenge_token'];
    if (twoFactor != null || challengeToken != null) {
      if (challengeToken is! String || challengeToken.isEmpty) {
        throw const FormatException(
          'The two-factor login response must include a challenge_token.',
        );
      }
      return (session: null, challengeToken: challengeToken);
    }
    return (session: _session(body), challengeToken: null);
  }

  Future<({String accessToken, String refreshToken, AuthUser user})>
  completeTwoFactorLogin(String challengeToken, String code) async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.authTwoFactorChallenge,
      data: {'challenge_token': challengeToken, 'code': code},
    );
    return _session(response.data);
  }

  Future<({String accessToken, String refreshToken, AuthUser user})> signup({
    required String firstName,
    required String lastName,
    String? middleName,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.authRegister,
      data: {
        'first_name': firstName,
        'last_name': lastName,
        if (middleName != null && middleName.isNotEmpty)
          'middle_name': middleName,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
    return _session(response.data);
  }

  Future<AuthUser> currentUser() async {
    final response = await _dio.get<Object?>(ApiEndpoints.authCurrentUser);
    final body = ApiResponse.object(response.data);
    final user = ApiResponse.object(body, field: 'user');
    final authorization = body['authorization'] is Map
        ? ApiResponse.object(body, field: 'authorization')
        : const <String, Object?>{};
    return _user({...user, ...authorization});
  }

  Future<void> logout() async {
    await _dio.post<Object?>(ApiEndpoints.authLogout);
  }

  Future<TwoFactorSetup> beginTwoFactorSetup({
    required String method,
    required String password,
  }) async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.authTwoFactor,
      data: {'password': password, 'method': method},
    );
    return TwoFactorSetupModel.fromJson({
      ...ApiResponse.object(response.data),
      'method': method,
    });
  }

  Future<List<String>> confirmTwoFactorSetup(String code) async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.authTwoFactorConfirm,
      data: {'code': code},
    );
    final body = ApiResponse.object(response.data);
    return ApiResponse.list(
      body,
      field: 'recovery_codes',
    ).map((value) => value.toString()).toList(growable: false);
  }

  Future<void> disableTwoFactor({required String password}) async {
    await _dio.delete<Object?>(
      ApiEndpoints.authTwoFactor,
      data: {'password': password},
    );
  }

  ({String accessToken, String refreshToken, AuthUser user}) _session(
    Object? response,
  ) {
    final data = ApiResponse.object(response);
    final accessToken = ApiResponse.requiredString(data, 'access_token');
    final refreshToken = ApiResponse.requiredString(data, 'refresh_token');
    return (
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: _user(ApiResponse.object(data, field: 'user')),
    );
  }

  AuthUser _user(Map<String, Object?> json) => AuthUserModel.fromJson(json);
}
