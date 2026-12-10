/// Centralizes Laravel API paths so data sources use the same route contract.
class ApiEndpoints {
  // Prevent callers from creating instances; all members are static.
  const ApiEndpoints._();

  // Authentication endpoints live in one contract shared by the data source
  // and token-refresh interceptor.
  static const authLogin = '/v1/auth/login';
  static const authRegister = '/v1/auth/signup';
  static const authCurrentUser = '/v1/auth/me';
  static const authLogout = '/v1/auth/logout';
  static const authRefresh = '/v1/auth/token/refresh';
  static const authTwoFactor = '/v1/auth/two-factor';
  static const authTwoFactorChallenge = '$authTwoFactor/verify';
  static const authTwoFactorConfirm = '$authTwoFactor/confirm';
  static const refreshTokenField = 'refresh_token';

  static const users = '/v1/users';
  static String user(String id) => '$users/$id';

  static const roles = '/v1/access-control/roles';
  static String role(String id) => '$roles/$id';

  static const permissions = '/v1/access-control/permissions';
  static String permission(String id) => '$permissions/$id';

  static String userRoles(String centralAuthId) =>
      '/v1/access-control/users/$centralAuthId/roles';
}
