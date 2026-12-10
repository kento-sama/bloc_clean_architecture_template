import 'package:clean_bloc/features/auth/domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  // Models stay in the data layer, where JSON parsing/API adaptation belongs.
  const AuthUserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.permissions,
    required super.roles,
    super.twoFactorEnabled,
  });

  factory AuthUserModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id == null) {
      throw const FormatException('The authenticated user must have an id.');
    }
    return AuthUserModel(
      id: id.toString(),
      name: _fullName(json),
      email: json['email']?.toString() ?? '',
      permissions: _names(json['permissions']),
      roles: _names(json['roles']),
      twoFactorEnabled:
          json['two_factor_enabled'] == true ||
          json['two_factor_confirmed_at'] != null ||
          (json['two_factor_method'] is String &&
              json['two_factor_method'] != 'disabled'),
    );
  }

  static Set<String> _names(Object? values) {
    if (values is! List) return const {};
    return values
        .map((value) {
          if (value is Map) return value['name']?.toString() ?? '';
          return value.toString();
        })
        .where((value) => value.isNotEmpty)
        .toSet();
  }

  static String _fullName(Map<String, Object?> json) {
    final explicit = json['name']?.toString().trim() ?? '';
    if (explicit.isNotEmpty) return explicit;
    return [json['first_name'], json['middle_name'], json['last_name']]
        .whereType<Object>()
        .map((part) => part.toString().trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
  }
}
