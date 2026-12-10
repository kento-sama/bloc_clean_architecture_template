import 'package:clean_bloc/features/auth/domain/entities/auth_user.dart';
import 'package:clean_bloc/features/auth/domain/entities/auth_login_result.dart';
import 'package:clean_bloc/features/auth/domain/entities/two_factor_setup.dart';

/// Authentication boundary used by the app layer.
abstract interface class AuthRepository {
  // The repository contract separates Cubits/use cases from Dio and Laravel.
  Future<AuthUser?> currentUser();
  Future<AuthLoginResult> login(String email, String password);
  Future<AuthUser> completeTwoFactorLogin(String challengeToken, String code);
  Future<AuthUser> signup({
    required String firstName,
    required String lastName,
    String? middleName,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<TwoFactorSetup> beginTwoFactorSetup({
    required String method,
    required String password,
  });
  Future<List<String>> confirmTwoFactorSetup(String code);
  Future<void> disableTwoFactor({required String password});
}
